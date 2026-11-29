// ============================================================================
// Kiseki Terminal — Yanami Anna Live Soda-Bubble Shader (Ghostty postprocess)
//
// Rising cerulean ramune soda bubbles with crisp specular rims, gentle
// Tsuwabuki blue-and-lemon drifting light motes, and subtle stairwell skylight
// breathing — code text stays razor sharp via `kiseki_bg_mask`.
// ============================================================================

float kiseki_hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

vec3 kiseki_unpremul(vec4 texel) {
    return texel.rgb / max(texel.a, 0.001);
}

// Rising hollow sparkling soda bubble layer (uv.y = 0 at top -> +time rises up)
vec2 kiseki_bubble_layer(vec2 dipUV, float gridScale, float speed, float seed, float baseRadius) {
    vec2 p = dipUV * gridScale;
    p.y += iTime * speed;

    vec2 id = floor(p);
    vec2 f = fract(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.68) {
        return vec2(0.0);
    }

    float h2 = kiseki_hash21(id * 1.73 + seed * 11.3);
    float wobble = sin(iTime * (1.15 + h * 0.85) + h2 * 6.28318) * 0.16;
    vec2 center = vec2((h2 - 0.5) * 0.42 + wobble, (h - 0.84) * 0.36);
    vec2 q = f - center;

    float r = baseRadius * (0.55 + 0.65 * h2);
    float d = length(q);

    // Crisp luminous glass rim + soft interior sheen
    float ringWidth = max(r * 0.24, 0.008);
    float rim = (1.0 - smoothstep(0.0, ringWidth, abs(d - r)));
    float body = (1.0 - smoothstep(0.0, r, d)) * 0.16;

    // Specular glint near top-left of each bubble
    float glintD = length(q - vec2(-r * 0.36, -r * 0.34));
    float glint = (1.0 - smoothstep(0.0, max(r * 0.34, 0.008), glintD)) * 0.95;

    float twinkle = 0.68 + 0.32 * sin(iTime * (1.6 + h * 1.4) + h2 * 12.0);
    float alpha = (rim * 0.82 + body) * twinkle;
    return vec2(alpha, glint * twinkle);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 res = max(iResolution.xy, vec2(1.0));
    vec2 uv = fragCoord / res;
    vec4 term = texture(iChannel0, uv);
    vec3 col = kiseki_unpremul(term);

    float bgMask = kiseki_bg_mask(term, uv);
    float narrow = kiseki_narrow_factor(res);

    // Gentle code-safe attenuation so left half stays calm while right sparkles
    float zoneFade = mix(
        0.34,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.16, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = max(clamp(min(res.x, res.y), 720.0, 1350.0), 1.0);
    vec2 dipUV = fragCoord / refUnit;
    vec2 dipSize = res / refUnit;

    float speed = KISEKI_PARAM_BUBBLE_SPEED;
    float bOp = KISEKI_PARAM_BUBBLE_OPACITY;

    // --- 1. Far rising fine ramune soda bubbles (Eco & Balanced) ------------
    vec2 farB = kiseki_bubble_layer(dipUV, 6.2, 0.32 * speed, 2.3, 0.055);
    vec3 sodaRim = mix(KISEKI_ACCENT_PRIMARY, vec3(0.84, 0.96, 1.0), 0.32);
    col += (sodaRim * farB.x + vec3(0.95, 0.99, 1.0) * farB.y * 0.55)
        * (bOp * 0.78) * zoneFade * bgMask;

    // --- 2. Subtle stairwell cool skylight / caustic breath (top-right) -----
    float breath = 0.5 + 0.5 * sin(iTime * KISEKI_PARAM_CAUSTIC_PULSE_HZ + uv.x * 2.4 - uv.y * 1.6);
    float cornerGlow = smoothstep(0.46, 0.96, uv.x) * (1.0 - smoothstep(0.10, 0.85, uv.y)) * narrow;
    col += KISEKI_ACCENT_PRIMARY * (cornerGlow * (0.025 + 0.035 * breath)) * bgMask;

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near larger rising bubbles with subtle lemon-gold refraction ----
    vec2 nearB = kiseki_bubble_layer(dipUV, 3.6, 0.48 * speed, 17.7, 0.088);
    vec3 nearCol = mix(KISEKI_ACCENT_PRIMARY, vec3(0.435, 0.890, 0.878), 0.38);
    vec3 glintCol = mix(vec3(0.95, 0.99, 1.0), KISEKI_ACCENT_SECONDARY, 0.42);
    col += (nearCol * nearB.x + glintCol * nearB.y * 0.72)
        * (bOp * 1.08) * zoneFade * bgMask * narrow;

    // --- 4. Soft summer bokeh motes in Tsuwabuki blue & lemon-yellow --------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.34 + 0.58 * fract(sin(fi * 19.31 + 1.7) * 43758.5453),
            0.18 + 0.68 * fract(sin(fi * 73.17 + 3.1) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.24 + fi * 0.05) + fi * 2.3) * 0.06,
            cos(iTime * (0.20 + fi * 0.04) + fi * 1.9) * 0.05
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float pulse = pow(0.5 + 0.5 * sin(iTime * (0.95 + fi * 0.22) + fi * 4.1), 2.2);
        float orb = exp(-d * 115.0) * 0.42 + exp(-d * 28.0) * 0.11;
        vec3 moteCol = (i < 2) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        col += moteCol * orb * pulse * zoneFade * bgMask * narrow;
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.52 + 0.38 * fract(sin(fi * 19.31 + 1.7) * 43758.5453),
            0.22 + 0.58 * fract(sin(fi * 73.17 + 3.1) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.24 + fi * 0.05) + fi * 2.3) * 0.05,
            cos(iTime * (0.20 + fi * 0.04) + fi * 1.9) * 0.04
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float pulse = pow(0.5 + 0.5 * sin(iTime * (0.95 + fi * 0.22) + fi * 4.1), 2.2);
        float orb = exp(-d * 115.0) * 0.38 + exp(-d * 28.0) * 0.10;
        vec3 moteCol = (i == 0) ? KISEKI_ACCENT_SECONDARY : KISEKI_ACCENT_PRIMARY;
        col += moteCol * orb * pulse * zoneFade * bgMask * narrow;
    }
#endif

    vec3 outRgb = clamp(col, 0.0, 1.0);
    fragColor = vec4(outRgb * term.a, term.a);
}
