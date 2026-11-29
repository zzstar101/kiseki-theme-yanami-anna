// ============================================================================
// Kiseki Terminal — Yanami Anna Live Soda-Bubble Shader (Windows Terminal)
//
// Rising cerulean ramune soda bubbles with crisp specular rims, gentle
// Tsuwabuki blue-and-lemon drifting light motes, and subtle stairwell skylight
// breathing — code text stays razor sharp via Source-Over compositing.
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

float kiseki_hash21(float2 p) {
    p = frac(p * float2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return frac(p.x * p.y);
}

float3 kiseki_sample_wall(float2 sampleUV, float2 imgSize, float texelPerPx) {
    float3 result;
#if KISEKI_QUALITY_LEVEL >= 2
    if (texelPerPx > 1.35) {
        float2 stepUV = texelPerPx / max(imgSize, float2(1.0, 1.0));
        float3 c0 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.125, -0.375) * stepUV)).rgb;
        float3 c1 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.375, -0.125) * stepUV)).rgb;
        float3 c2 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.375, 0.125) * stepUV)).rgb;
        float3 c3 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.125, 0.375) * stepUV)).rgb;
        result = 0.25 * (c0 + c1 + c2 + c3);
    } else {
        result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
    }
#else
    result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
#endif
    return result;
}

float2 kiseki_bubble_layer(float2 dipUV, float gridScale, float speed, float seed, float baseRadius) {
    float2 p = dipUV * gridScale;
    p.y += Time * speed;

    float2 id = floor(p);
    float2 f = frac(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.68) {
        return float2(0.0, 0.0);
    }

    float h2 = kiseki_hash21(id * 1.73 + seed * 11.3);
    float wobble = sin(Time * (1.15 + h * 0.85) + h2 * 6.28318) * 0.16;
    float2 center = float2((h2 - 0.5) * 0.42 + wobble, (h - 0.84) * 0.36);
    float2 q = f - center;

    float r = baseRadius * (0.55 + 0.65 * h2);
    float d = length(q);

    float ringWidth = max(r * 0.24, 0.008);
    float rim = (1.0 - smoothstep(0.0, ringWidth, abs(d - r)));
    float body = (1.0 - smoothstep(0.0, r, d)) * 0.16;

    float glintD = length(q - float2(-r * 0.36, -r * 0.34));
    float glint = (1.0 - smoothstep(0.0, max(r * 0.34, 0.008), glintD)) * 0.95;

    float twinkle = 0.68 + 0.32 * sin(Time * (1.6 + h * 1.4) + h2 * 12.0);
    float alpha = (rim * 0.82 + body) * twinkle;
    return float2(alpha, glint * twinkle);
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
    float texW, texH;
    shaderTexture.GetDimensions(texW, texH);
    float2 texSize = max(float2(texW, texH), float2(1.0, 1.0));
    float2 uv = saturate(pos.xy / texSize);
    float4 term = shaderTexture.Load(int3(pos.xy, 0));

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 imgSize = max(float2(imgW, imgH), float2(1.0, 1.0));
    float coverage, texelPerPx;
    float2 imgUV = kiseki_wallpaper_uv(uv, texSize, imgSize, coverage, texelPerPx);

    float narrow = kiseki_narrow_factor(texSize);
    float bgOpacity = KISEKI_BG_OPACITY * lerp(0.28, 1.0, narrow) * coverage;

    float3 wall = kiseki_sample_wall(imgUV, imgSize, texelPerPx);
    float3 animBg = lerp(KISEKI_BASE_BG, wall, bgOpacity);

    float zoneFade = lerp(
        0.34,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.16, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = max(clamp(min(texSize.x, texSize.y), 720.0, 1350.0), 1.0);
    float2 dipUV = pos.xy / refUnit;
    float2 dipSize = texSize / refUnit;

    float speed = KISEKI_PARAM_BUBBLE_SPEED;
    float bOp = KISEKI_PARAM_BUBBLE_OPACITY;

    // --- 1. Far rising fine ramune soda bubbles (Eco & Balanced) ------------
    float2 farB = kiseki_bubble_layer(dipUV, 6.2, 0.32 * speed, 2.3, 0.055);
    float3 sodaRim = lerp(KISEKI_ACCENT_PRIMARY, float3(0.84, 0.96, 1.0), 0.32);
    animBg += (sodaRim * farB.x + float3(0.95, 0.99, 1.0) * farB.y * 0.55)
        * (bOp * 0.78) * zoneFade;

    // --- 2. Subtle stairwell cool skylight / caustic breath (top-right) -----
    float breath = 0.5 + 0.5 * sin(Time * KISEKI_PARAM_CAUSTIC_PULSE_HZ + uv.x * 2.4 - uv.y * 1.6);
    float cornerGlow = smoothstep(0.46, 0.96, uv.x) * (1.0 - smoothstep(0.10, 0.85, uv.y)) * narrow;
    animBg += KISEKI_ACCENT_PRIMARY * (cornerGlow * (0.025 + 0.035 * breath));

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near larger rising bubbles with subtle lemon-gold refraction ----
    float2 nearB = kiseki_bubble_layer(dipUV, 3.6, 0.48 * speed, 17.7, 0.088);
    float3 nearCol = lerp(KISEKI_ACCENT_PRIMARY, float3(0.435, 0.890, 0.878), 0.38);
    float3 glintCol = lerp(float3(0.95, 0.99, 1.0), KISEKI_ACCENT_SECONDARY, 0.42);
    animBg += (nearCol * nearB.x + glintCol * nearB.y * 0.72)
        * (bOp * 1.08) * zoneFade * narrow;

    // --- 4. Soft summer bokeh motes in Tsuwabuki blue & lemon-yellow --------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float2 center = float2(
            0.34 + 0.58 * frac(sin(fi * 19.31 + 1.7) * 43758.5453),
            0.18 + 0.68 * frac(sin(fi * 73.17 + 3.1) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.24 + fi * 0.05) + fi * 2.3) * 0.06,
            cos(Time * (0.20 + fi * 0.04) + fi * 1.9) * 0.05
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float pulse = pow(0.5 + 0.5 * sin(Time * (0.95 + fi * 0.22) + fi * 4.1), 2.2);
        float orb = exp(-d * 115.0) * 0.42 + exp(-d * 28.0) * 0.11;
        float3 moteCol = (i < 2) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        animBg += moteCol * orb * pulse * zoneFade * narrow;
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        float2 center = float2(
            0.52 + 0.38 * frac(sin(fi * 19.31 + 1.7) * 43758.5453),
            0.22 + 0.58 * frac(sin(fi * 73.17 + 3.1) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.24 + fi * 0.05) + fi * 2.3) * 0.05,
            cos(Time * (0.20 + fi * 0.04) + fi * 1.9) * 0.04
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float pulse = pow(0.5 + 0.5 * sin(Time * (0.95 + fi * 0.22) + fi * 4.1), 2.2);
        float orb = exp(-d * 115.0) * 0.38 + exp(-d * 28.0) * 0.10;
        float3 moteCol = (i == 0) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        animBg += moteCol * orb * pulse * zoneFade * narrow;
    }
#endif

    // --- 5. Exact Porter-Duff Source-Over compositing -----------------------
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}
