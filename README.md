# Yanami Anna · 八奈见杏菜 (`@zzstar101/yanami-anna`) — Kiseki Terminal v2 Theme

> **败犬蓝夏 · 八奈见杏菜深蓝波子汽水与 4K 吃货物语**
> Deep cerulean summer, rising soda bubbles & 4K losing-heroine charm — a universal Kiseki Terminal v2 theme pack (`terminal` + `coding-agent`, tuned for **Pi**).

![Yanami Anna Preview](./theme/previews/preview.png)

## Highlights

- **Cerulean & Lemon-Ribbon Palette (WCAG 2.1 Verified)**: Deep stairwell indigo reading surfaces (`#0B1320` / `#132033`), sky-blue ramune primary accent (`#52B8FF`), Tsuwabuki double-ribbon lemon yellow (`#F7D154`), and mint-soda highlights (`#6FE3E0`).
- **Right-Anchored Wallpaper with Code-Safe Zone**: Atmospheric dark stairwell scene shifted to the right with a clean left-side `codeSafeZone` so code, diffs, and agent output remain crisp and legible.
- **Dual-Backend Live Soda-Bubble Shaders (`GLSL` + `HLSL`)**: Parameterized rising soda bubbles and soft caustic bokeh validated by `naga` across `eco` and `balanced` profiles.
- **Bubble-Pill Prompt & 4K Fastfetch Card**: Rounded `bubble-pill` prompt preset (Starship + Oh My Posh parity, `★` badge, `4K` error pill), custom TrueColor pixel sailor-bow Fastfetch logo, and transparent-surface Pi Coding Agent tuning (`tunedFor: ["pi"]`).

## Install

### Via Kiseki Gallery (recommended)

```bash
kiseki theme install @zzstar101/yanami-anna
kiseki use yanami-anna
```

*(Whenever unambiguous, the short slug `kiseki theme install yanami-anna` works too.)*

### Direct from GitHub

```bash
kiseki theme install github:zzstar101/kiseki-theme-yanami-anna#theme
kiseki use yanami-anna
```

### 5-Layer Mix Examples (`compose`)

```bash
# Use Yanami Anna's rising soda-bubble shader & wallpaper with another palette
kiseki compose --atmosphere yanami-anna

# Pair Yanami Anna's cerulean-lemon palette with Shinkai Rain atmosphere
kiseki compose --palette yanami-anna --atmosphere shinkai-rain
```

## Palette

| Role | Token | Hex |
| :--- | :--- | :--- |
| Base Surface | `surfaces.base` | `#0B1320` |
| Elevated Surface | `surfaces.surface0` | `#132033` |
| Primary Text | `text.primary` | `#E9F3FF` |
| Primary Accent | `accents.primary` | `#52B8FF` |
| Secondary Accent | `accents.secondary` | `#F7D154` |
| Tertiary Accent | `accents.tertiary` | `#6FE3E0` |
| Keyword | `syntax.keyword` | `#B5A3FF` |
| Function | `syntax.function` | `#52B8FF` |
| String | `syntax.string` | `#7CE3B5` |
| Number / Constant | `syntax.number` | `#F7D154` |

## Credits & License

Theme definitions, shaders, and pixel logo are licensed under the [MIT License](./LICENSE). See [theme/CREDITS.md](./theme/CREDITS.md) for full asset attribution and font license references.
