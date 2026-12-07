# Design System: gofree Obsidian ESC Dark Edition

## 1. Visual Theme & Atmosphere
Deep anodized obsidian dark hardware meets liberating modern macOS kinetic typography, directly drawn from gofree's winged ESC keycap emblem.
- **Density:** Gallery-Airy & Sculptural (3/10) — expansive negative space, floating translucent macOS layers, zero boxy clutter.
- **Variance:** Offset Asymmetric (8/10) — dramatic oversized display type, layered floating window collage, open borderless metrics, cinema-framed stages.
- **Motion:** Cinematic Choreography (7/10) — spring physics (`stiffness: 110, damping: 20`), subtle radial rim glow, smooth stage transitions.

## 2. Color Palette & Roles
- **Anodized Obsidian Canvas (`#0B0B10`)**: Primary deep charcoal-violet page background (never pure `#000000`).
- **Titanium Glass Surface (`#13131C` / `rgba(255, 255, 255, 0.04)`)**: Frosted floating containers and workspace stages with `backdrop-filter: blur(24px)`.
- **Obsidian Rim Border (`rgba(255, 255, 255, 0.09)`)**: Crisp 1px specular rim strokes.
- **Alabaster Ink (`#F7F7FA`)**: High-contrast primary display & body headings.
- **Steel Mist (`#9E9EA9`)**: Relaxed body copy and secondary descriptions.
- **Electric ESC Orange (`#FF5A1F`, hover `#FF7238`)**: Primary brand accent for primary CTAs, active tabs, and soft ambient rim lighting behind hardware frames.
- **Wing Lime (`#9CEE42`)**: Secondary semantic highlight exclusively for live active rest status, 30s countdown completion, and NSDR audio readiness.

## 3. Typography Rules
- **Display:** `Space Grotesk`, `SF Pro Display`, `PingFang SC` — oversized sculptural headlines (`clamp(2.75rem, 5.2vw, 4.5rem)`), tight tracking (`-0.03em`), weight `700`.
- **Body:** `SF Pro Text`, `PingFang SC`, `Noto Sans SC` — relaxed leading (`1.65`), maximum `62ch` measure, `#9E9EA9`.
- **Mono:** `JetBrains Mono`, `SF Mono` — macOS technical badges, live countdowns (`30s`), and Gatekeeper terminal commands.
- **Banned:** `Inter`, generic serifs, pure `#000000`, generic AI-purple neon gradients.

## 4. Component & Layout Principles
- **Floating Pill Navbar:** Detached frosted glass top bar (`max-w-[1180px]`, `rounded-full`) with gofree winged ESC emblem, 4 crisp links, and single `#FF5A1F` `下载 macOS 版` CTA.
- **Sculptural Asymmetric Hero:** Dramatic oversized headline (`工作的目的，是获得自由。`) with warm `#FF5A1F` ambient rim glow behind a layered floating macOS menu bar + 3D I-Ching + AI rest popup showcase.
- **Open Typographic Metrics Strip:** Borderless 4-column typographic rhythm (`0 Electron`, `25 AI 短片`, `228 项自检`, `100% 本地`) separated only by subtle vertical hairlines.
- **Dark Cinema Workspace & Video Stages:** Interactive 4-tab dark workspace stage, live looping AI rest showcase highlighting casting suppression and `30s 未点自动隐藏记「忙死了」`, dark studio Bento (`12` + `6/6` asymmetric grid), sleek terminal install bar, and bold ESC manifesto closing banner.
- **Strict Mobile Collapse (< 768px):** Single-column collapse, `min-h-[100dvh]`, zero horizontal overflow.

## 5. Anti-Patterns (Banned)
- No emojis, no em-dashes (`—`), no `Inter`, no pure `#000000`, no generic 3-equal-card rows, no overlaid pills on screenshots or videos, no scroll arrows.
