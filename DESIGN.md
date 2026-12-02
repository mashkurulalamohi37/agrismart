# AgriSmart-BD — Design System Specification (DESIGN.md)
*Standard: Awesome DESIGN.md (VoltAgent) / Precision Agritech Design System*
*Version: 1.0.0 — Target Platform: Flutter Mobile & Responsive Web*

---

## 1. Brand Identity & Design Philosophy

AgriSmart-BD is a mission-critical, AI-driven precision agriculture and farmer advisory platform tailored for Bangladesh's agricultural ecosystem. The design language marries **Linear-grade engineering precision** with **accessible, high-contrast, nature-grounded ergonomics** designed for outdoor visibility in bright sunlight and effortless one-handed smartphone use.

### Core Tenets
1. **Field-First Ergonomics**: High-contrast contrast ratios (WCAG AAA compliant for sunlight readability), large touch targets (minimum 48x48 dp), and clear visual hierarchy.
2. **Zero Slop**: No generic blue-to-purple gradient text, no emoji icon badges in headers, and no ambiguous cartoon illustrations. All iconography uses crisp, clean vector geometry.
3. **Data Density with Breathing Room**: Telemetry and agronomic figures (moisture, pH, NPK, pricing, yield) are displayed in crisp, tabular and gauged cards with precise units and status indicators.
4. **Bilingual Elegance**: Symmetrical typographic rhythm supporting both English and Bangla (*হিন্দ শিলিগুড়ি / Hind Siliguri* & *Inter*), ensuring Bengali glyphs and diacritics never truncate or collide with borders.

---

## 2. Taste & Calibration Parameters

| Parameter | Calibrated Value | Rationale |
| :--- | :--- | :--- |
| **BOLD (Design Variance)** | **82 / 100** | High visual personality rooted in modern agronomy; bold status chips, organic cards, vivid sensor dials. |
| **MOTION (Motion Intensity)** | **65 / 100** | Smooth micro-interactions; subtle 250ms ease-out transitions, live sensor pulse indicators, smooth drawer and tab shifts. |
| **DENSITY (Visual Density)** | **76 / 100** | Balanced for mobile field use: compact IoT telemetry badges paired with spacious interactive CTA touch areas. |

---

## 3. Color Palette & Design Tokens

### Primary Palette (Organic Agritech)
- **Primary Deep Forest**: `#1B5E20` — Dominant brand anchor, app bars, primary actions, active navigation states.
- **Primary Emerald**: `#2E7D32` — Interactive buttons, healthy crop status, high-confidence badges.
- **Primary Mint Green**: `#10B981` — Success indicators, active pump state, optimal sensor zone.
- **Primary Subtle Wash**: `#ECFDF5` — Background for selected chips, positive cards, table highlights.

### Accent & Harvest Palette
- **Harvest Gold**: `#F59E0B` — Crop advisory highlights, pending actions, moderate severity warnings.
- **Sunlit Amber**: `#D97706` — Market price highlights, yield projections, fertilizer indicators.
- **Warm Earth / Soil Bronze**: `#78350F` — Soil type badges, land preparation steps, earth metrics.

### Telemetry & IoT Accents
- **IoT Azure / Water**: `#0284C7` — Soil moisture, irrigation valves, water conservation metrics, rainfall charts.
- **Sky Tint**: `#E0F2FE` — Irrigation card backgrounds, humidity indicators.
- **Phosphorus Purple**: `#7C3AED` — Soil nutrient N-P-K secondary metrics.

### Neutral & Background Scale
- **Canvas / App Background**: `#F8FAF9` — Crisp, cool organic off-white preventing outdoor glare.
- **Surface / Card Background**: `#FFFFFF` — Pure white for elevated content cards.
- **Surface Hover / Subsurface**: `#F1F5F3` — Subdued card borders and pressed states.
- **Border Default**: `#E2E8F0` — Subtle 1px divider and card container outline.
- **Border Strong**: `#CBD5E1` — Input container borders and active card outlines.
- **Text Primary (Charcoal)**: `#0F172A` — High-contrast headlines and critical values.
- **Text Secondary (Slate)**: `#475569` — Labels, subheaders, and helper instructions.
- **Text Muted**: `#94A3B8` — Timestamps, metadata, inactive tab labels.

### Semantic & Status Tokens
- **Optimal / Healthy**: `#16A34A` (Background: `#DCFCE7`, Border: `#86EFAC`)
- **Warning / Moderate**: `#EA580C` (Background: `#FFEDD5`, Border: `#FDBA74`)
- **Critical / Danger**: `#DC2626` (Background: `#FEE2E2`, Border: `#FCA5A5`)
- **Info / Advisory**: `#0284C7` (Background: `#E0F2FE`, Border: `#7DD3FC`)

---

## 4. Typography Scale (Inter & Hind Siliguri)

All font weights and line heights are calibrated to ensure Bengali and English text render with identical vertical alignment and zero descender clipping.

| Token | Size (sp/dp) | Weight | Line Height | Usage |
| :--- | :--- | :--- | :--- | :--- |
| `displayLarge` | 28 | Bold (700) | 36 dp | Hero onboarding headers, modal titles |
| `displayMedium`| 22 | SemiBold (600) | 28 dp | Top app bar titles, key metric numbers |
| `headlineSmall` | 18 | SemiBold (600) | 24 dp | Card section headers, disease name titles |
| `titleMedium`   | 16 | Medium (500) | 22 dp | List item titles, button labels, tabs |
| `bodyLarge`     | 15 | Regular (400) | 22 dp | Advisory body text, descriptions |
| `bodyMedium`    | 13 | Regular (400) | 18 dp | Field labels, sensor unit values |
| `labelSmall`    | 11 | SemiBold (600) | 14 dp | Status chips, timestamp tags, badge text |

---

## 5. Spacing, Radii & Elevation Tokens

### Spacing Scale (4px Base Grid)
- `space-xs`: `4dp`
- `space-sm`: `8dp`
- `space-md`: `12dp`
- `space-base`: `16dp` — Default card padding and horizontal screen gutters
- `space-lg`: `20dp`
- `space-xl`: `24dp`
- `space-2xl`: `32dp`
- `space-3xl`: `40dp`

### Border Radii
- `radius-sm`: `6dp` — Small badges, mini chips
- `radius-md`: `12dp` — Standard input fields, status alerts
- `radius-lg`: `16dp` — Main content cards, dialog containers
- `radius-xl`: `24dp` — Bottom sheets, hero banners
- `radius-full`: `999dp` — Circular avatar buttons, pill chips

### Elevation & Shadows
- **Card Subtle**: `BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))`
- **Card Elevated**: `BoxShadow(color: Color(0x12000000), blurRadius: 16, offset: Offset(0, 4))`
- **Floating Bar**: `BoxShadow(color: Color(0x1A0F172A), blurRadius: 20, offset: Offset(0, -4))`

---

## 6. Anti-Slop Component Guidelines

1. **Icons**: Use crisp Material Vector Symbols or SVG outlines. Never insert unicode emojis (`🌾`, `💧`, `🐛`) inside actionable buttons or headers.
2. **Touch Ergonomics**: All interactive elements (toggles, chips, buttons, icon buttons) enforce a minimum hit box of `48 x 48 dp`.
3. **Loading States**: Every asynchronous operation (AI Scanning, IoT telemetry refresh, Weather sync, Marketplace filtering) must show a dedicated indeterminate circular spinner with a descriptive status message (e.g., *"Analyzing leaf pattern with computer vision..."* / *"পাতার লক্ষণ বিশ্লেষণ করা হচ্ছে..."*).
4. **Empty & Error States**: Clear, encouraging states with actionable retry buttons and fallback contact info (e.g., DAE Helpline 16123).
5. **No Clashing Gradients**: Avoid decorative AI rainbow gradients. Gradients are restricted to soft, subtle linear tints for hero headers (e.g., Deep Forest Green `#1B5E20` to Emerald `#2E7D32`).

---

## 7. App Screens Architecture

1. **Screen 01: Language & Onboarding**: Bilingual selector (বাংলা / English), app mission walkthrough.
2. **Screen 02: Farmer Dashboard (Home)**: Farm status, live sensor snapshot, quick advisory banner, core feature grid.
3. **Screen 03: AI Crop Disease & Pest Doctor**: Camera/gallery scan simulation, sample leaf presets, diagnosis card, remedies.
4. **Screen 04: IoT Field Telemetry & Soil Health**: Real-time gauge dials (Moisture, Temp, Humidity, pH, NPK), live trend charts, gateway status.
5. **Screen 05: Intelligent Smart Irrigation**: Automated/Manual modes, pump toggle, threshold sliders, water savings tracker.
6. **Screen 06: AI Crop Suitability & Yield Forecaster**: Soil, seasonal, and regional advisor with estimated production & profit calculation.
7. **Screen 07: Fertilizer & Soil Nutrient Calculator**: Stage-based N-P-K & fertilizer doses (Urea, TSP, MoP, Gypsum, Zinc) for selected acreage.
8. **Screen 08: Climate-Smart Weather & DAE Advisories**: 7-day agricultural weather forecast, storm/flood alerts, expert farming tips.
9. **Screen 09: Digital Krishi Marketplace**: Live DAM market prices, crop selling/buying cards, farm equipment rentals, post listing dialog.
10. **Screen 10: Multilingual AI Krishi Assistant**: AI chat interface with voice read-aloud simulation and quick agronomic inquiry chips.
11. **Screen 11: Farmer Profile & Plot Manager**: Land acreage registration, crop cycle tracking, helpline shortcuts, settings.
