# Design System: gofree Single-Sheet Desk Almanac

## 1. Visual Theme & Atmosphere
A **Single-Sheet Archival Paper & Swiss Horology** desktop instrument for the macOS menu bar. Instead of stacking rounded boxes or widget cards, the entire popover is crafted as one unified tactile surface — warm archival paper in daylight and anodized carbon at night — structured solely by razor-sharp `0.5pt` ink hairlines, an immutable `18pt` horizontal baseline, and restrained progressive disclosure.
- **Density:** `5 / 10` — Editorial & Breathable; eliminates duplicate entry points and compacts the resting popover height to ~`570–610px`.
- **Variance:** `7 / 10` — Asymmetric masthead (`MM / YYYY` + lunar subtitle), borderless 7-column calendar plate, and a 3-tab single-focus lower deck (`今日` · `节律` · `修身`).
- **Motion:** `4 / 10` — Quiet mechanical restraint ("still as a watch, responsive on touch"). Zero idle animations; subtle 140ms hover washes and spring tab-underline glides.

## 2. Color Palette & Roles
One continuous surface material + one museum-grade **Cinnabar Seal** accent (saturation < 80%). Zero pure `#000000`, zero neon glows, zero stacked card boxes.

### Light Mode (Warm Archival Paper)
- **Archival Paper** (`#F7F5F0`) — Continuous single-sheet canvas (`surface`, `divineSurface`).
- **Ivory Float** (`#FDFBF7`) — Elevated floating tooltip/popover surface (`cardSolid`, `divineCard`).
- **Debossed Paper** (`#EDEAE3`) — Subtle hover well and recessed info inset (`innerFill`, `tileFill`, `divineInset`).
- **Pine Soot Ink** (`#1C1A18`) — Primary display numerals, headlines, non-today selected day stamp (`divineInk`, `selectedFill`, `jieqi`).
- **Warm Slate** (`#5E5A54`) — Secondary labels, lunar/weekday text, secondary indicators (`textSecondary`, `divineInkSecondary`, `work`, `earnings`).
- **Stone Mist** (`#969188`) — Tertiary metadata, weekday headers, timestamps (`textTertiary`, `divineInkTertiary`).
- **Ink Hairline** (`rgba(28, 26, 24, 0.10)`) — Crisp `0.5pt` dividing rules (`hairline`, `divineHairline`).
- **Cinnabar Seal** (`#B83B24`, bright `#CC4B33`) — **Singular Accent** (67% sat < 80%, WCAG AA 5.8:1 on `#F7F5F0`) for today's date stamp, holiday countdown, active tab underline, and primary ritual cues.

### Dark Mode (Anodized Carbon)
- **Anodized Carbon** (`#141416`) — Continuous matte canvas (`surface`, `divineSurface`), never `#000000`.
- **Carbon Float** (`#1C1C20`) — Floating tooltip surface (`cardSolid`, `divineCard`).
- **Machined Well** (`#1F1F23`) — Subtle hover wash and inset grid (`innerFill`, `tileFill`, `divineInset`).
- **Warm Paper White** (`#F2EFE9`) — Primary typography and non-today selected stamp (`divineInk`, `selectedFill`, `jieqi`).
- **Muted Pewter** (`#A29E96`) — Secondary labels and descriptions (`textSecondary`, `divineInkSecondary`, `work`, `earnings`).
- **Graphite Ash** (`#6B6862`) — Tertiary captions and weekday titles (`textTertiary`, `divineInkTertiary`).
- **Chalk Hairline** (`rgba(242, 239, 233, 0.10)`) — Crisp `0.5pt` dividing rules (`hairline`, `divineHairline`).
- **Ember Seal** (`#D95B3D`, bright `#E36E52`) — **Singular Accent** (68% sat < 80%, WCAG AA 5.2:1 on `#141416`).

## 3. Typography Rules
- **Masthead Numerals:** Tightly tracked display month (`28pt`, `.semibold`, `-1.0` tracking, `.monospacedDigit()`) paired with `/ YYYY` (`13–15pt`, `.monospaced`).
- **Body & Controls:** Clean system sans-serif (`10.5–13pt`) with generous vertical row breathing room (`22–38pt` row heights).
- **Monospace Data:** Strictly `.monospaced()` / `.monospacedDigit()` on dates, temperatures, market timestamps, tickers, EPS figures, and `DD / MM` progress counters.
- **Banned:** `Inter`, generic serifs (`Times New Roman`, `Georgia`, `Garamond`), decorative emoji/symbol noise (`▼▲★｜`), and boilerplate footer disclaimers.

## 4. Component Stylings
- **Zero Card-Stacking:** Primary calendar, telemetry rows, and market ledgers print directly onto the single archival sheet separated by `0.5pt` `Hairline(inset: 18)` rules.
- **Calendar Stamps:** Sharp `7pt` rounded squircles (`38pt` height); today selected uses solid Cinnabar Seal, non-today selected uses inverted Pine Soot / Paper White stamp with a `3pt` Cinnabar dot.
- **Underline Tabs:** Clean `今日 · 节律 · 修身` text tabs (`36pt` bar) with a `1.5pt` sliding Cinnabar indicator rule (`matchedGeometryEffect`).
- **Micro-Chips & Action Pills:** Hairline-bordered `5–6pt` pills (`0.75pt` stroke) for FOMC/holiday tags and rest/practice triggers.

## 5. Layout Principles
- **Strict `18pt` Vertical Alignment Axis:** Masthead left edge, horizontal hairlines, calendar grid edges, tab bar, market rows, and footer weather all lock to the exact same `18pt` inset.
- **Progressive Disclosure:** Lower half switches cleanly between **`今日`** (US Market ledger + Almanac + System Calendar), **`节律`** (Rest reminder + Lunch Nap NSDR + cleaned Focus Music), and **`修身`** (Takashima Divination + YiJinJing 12 Postures).
- **Whisper-Quiet Footer (`38pt`):** Left monochrome weather readout; right utility icons (`两月`, `刷新`, `设置`).

## 6. Motion & Interaction
- **Mechanical Calm:** Zero idle looping animations on resting countdowns (`LivePulseDot` animates only during an active rest session or active music playback, stopping cleanly on `.onDisappear`).
- **Snappy Springs:** Tab underline glide (`response: 0.24, dampingFraction: 0.82`) and smooth `140ms` hover washes.

## 7. Anti-Patterns (Banned)
- No stacked white cards-on-gray (`card-in-card` clutter).
- No duplicate action entries across rows and toolbars.
- No emojis, decorative YouTube title symbols, or colloquial debug labels.
- No pure `#000000`, neon glows, oversaturated accents (`>= 80%`), or `Inter` font.
