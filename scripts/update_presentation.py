"""Build the concise 15-slide AgriSmart-BD presentation deck:
- Presentation outline
- Combined Slide 6 (Underground Soil Depth + Crop & Rice Leaf Image Capture)
- Merged Dataset slide without NASA POWER
- Condensed 2-slide ML section (Existing Baselines vs. Our Yield-Offset Model + Test Results & Gains)
- Concise cross-topic Research Gaps
- Embedded Prototype Video before Thank You
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Inches, Pt


# Exact AgriSmart-BD PPTX Palette
DARK_GREEN = RGBColor(0x14, 0x45, 0x2F)
GOLD = RGBColor(0xC9, 0x9A, 0x2E)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
NAVY = RGBColor(0x12, 0x23, 0x3D)
AMBER = RGBColor(0xC2, 0x5A, 0x0C)
AMBER_BRIGHT = RGBColor(0xE0, 0x7B, 0x1F)
EMERALD = RGBColor(0x2E, 0x7D, 0x32)
AZURE = RGBColor(0x02, 0x84, 0xC7)
LIGHT_CARD = RGBColor(0xF0, 0xF4, 0xF8)
MINT_CARD = RGBColor(0xE8, 0xF2, 0xEA)
BORDER_GRAY = RGBColor(0xD8, 0xE2, 0xEC)
BODY_TEXT = RGBColor(0x1F, 0x29, 0x37)
MUTED_FOOTER = RGBColor(0x7A, 0x87, 0x94)
SLATE = RGBColor(0x47, 0x55, 0x69)
SOFT_GOLD_TEXT = RGBColor(0xF2, 0xB3, 0x7A)


def extract_chrome_logos(prs: Presentation, tmp_dir: Path) -> tuple[Path, Path]:
    s1 = prs.slides[0]
    pics = [sh for sh in s1.shapes if sh.shape_type == 13]
    pics_sorted = sorted(pics, key=lambda s: s.left)
    left_logo = tmp_dir / "logo_left.png"
    right_logo = tmp_dir / "logo_right.png"
    left_logo.write_bytes(pics_sorted[0].image.blob)
    right_logo.write_bytes(pics_sorted[-1].image.blob)
    return left_logo, right_logo


def add_rounded_rect(
    slide,
    left: float,
    top: float,
    width: float,
    height: float,
    fill_color: RGBColor,
    line_color: RGBColor | None = None,
    line_pt: float = 0.75,
    radius: float = 0.06,
):
    sh = slide.shapes.add_shape(
        MSO_SHAPE.ROUNDED_RECTANGLE,
        Inches(left),
        Inches(top),
        Inches(width),
        Inches(height),
    )
    sh.adjustments[0] = radius
    sh.fill.solid()
    sh.fill.fore_color.rgb = fill_color
    if line_color is None:
        sh.line.fill.background()
    else:
        sh.line.color.rgb = line_color
        sh.line.width = Pt(line_pt)
    return sh


def add_rect(slide, left: float, top: float, width: float, height: float, fill_color: RGBColor):
    sh = slide.shapes.add_shape(
        MSO_SHAPE.RECTANGLE,
        Inches(left),
        Inches(top),
        Inches(width),
        Inches(height),
    )
    sh.fill.solid()
    sh.fill.fore_color.rgb = fill_color
    sh.line.fill.background()
    return sh


def add_textbox(
    slide,
    left: float,
    top: float,
    width: float,
    height: float,
    text: str,
    font_size: float = 12,
    bold: bool = False,
    color: RGBColor = BODY_TEXT,
    align: PP_ALIGN = PP_ALIGN.LEFT,
    valign: MSO_ANCHOR = MSO_ANCHOR.TOP,
    font_name: str = "Calibri",
):
    tb = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = valign
    tf.margin_left = Inches(0.04)
    tf.margin_right = Inches(0.04)
    tf.margin_top = Inches(0.02)
    tf.margin_bottom = Inches(0.02)
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.name = font_name
    run.font.size = Pt(font_size)
    run.font.bold = bold
    run.font.color.rgb = color
    return tb


def apply_standard_chrome(slide, title: str, left_logo: Path, right_logo: Path, page_num: str = "") -> None:
    add_rect(slide, 0, 0, 10.0, 5.625, WHITE)
    add_rect(slide, 0, 0, 10.0, 0.68, DARK_GREEN)
    add_rect(slide, 0, 0.68, 10.0, 0.04, GOLD)

    for cx, img_path in [(0.08, left_logo), (9.36, right_logo)]:
        badge = slide.shapes.add_shape(MSO_SHAPE.OVAL, Inches(cx), Inches(0.06), Inches(0.56), Inches(0.56))
        badge.fill.solid()
        badge.fill.fore_color.rgb = WHITE
        badge.line.fill.background()
        slide.shapes.add_picture(str(img_path), Inches(cx + 0.04), Inches(0.10), Inches(0.48), Inches(0.48))

    add_textbox(
        slide, 0.80, 0.00, 8.40, 0.68, title,
        font_size=22.5, bold=True, color=WHITE, align=PP_ALIGN.LEFT, valign=MSO_ANCHOR.MIDDLE,
    )
    add_rect(slide, 0, 5.47, 10.0, 0.04, GOLD)
    add_textbox(slide, 0.55, 5.20, 6.00, 0.22, "AgriSmart-BD  ·  BAUST, Dept. of CSE", font_size=9, color=MUTED_FOOTER)
    add_textbox(slide, 9.00, 5.20, 0.60, 0.22, page_num, font_size=9, color=MUTED_FOOTER, align=PP_ALIGN.RIGHT)


def clear_slide_shapes(slide) -> None:
    spTree = slide.shapes._spTree
    for sh in list(slide.shapes):
        spTree.remove(sh._element)


def new_blank_slide(prs: Presentation):
    slide = prs.slides.add_slide(prs.slide_layouts[0])
    clear_slide_shapes(slide)
    return slide


def add_picture_fit(slide, img_path: Path, box_x: float, box_y: float, box_w: float, box_h: float) -> None:
    with Image.open(img_path) as im:
        iw, ih = im.size
    scale = min(box_w / iw, box_h / ih)
    w = iw * scale
    h = ih * scale
    x = box_x + (box_w - w) / 2.0
    y = box_y + (box_h - h) / 2.0
    slide.shapes.add_picture(str(img_path), Inches(x), Inches(y), Inches(w), Inches(h))


def build_outline_slide(prs: Presentation, left_logo: Path, right_logo: Path):
    slide = new_blank_slide(prs)
    apply_standard_chrome(slide, "Presentation outline", left_logo, right_logo)

    add_textbox(
        slide, 0.55, 0.82, 8.90, 0.28,
        "AGENDA  ·  PLATFORM, DUAL-VIEW CAPTURE, ML COMPARISON & DEMO",
        font_size=10, bold=True, color=AMBER,
    )

    items = [
        ("01", "Platform & Architecture", "Farmer modules, system architecture & multimodal novelty", DARK_GREEN),
        ("02", "Dual-View Field Imaging", "Underground soil profile (15–45 cm) + rice leaf lesion ROI", EMERALD),
        ("03", "Dataset Profile (Merged)", "SPAS-Dataset-BD, SRDI, BMD weather + planned field data", NAVY),
        ("04", "Model Comparison & Results", "Why Yield-Offset RF beats baselines (R² = 0.9769, -56% RMSE)", DARK_GREEN),
        ("05", "Research Gaps & Impact", "Key smart-agriculture challenges, SDG impact & 9-month plan", AMBER),
        ("06", "Live Prototype Demo", "Walkthrough video of the bilingual AgriSmart-BD platform", NAVY),
    ]

    for idx, (num, heading, desc, accent) in enumerate(items):
        col = idx % 2
        row = idx // 2
        x = 0.55 + col * 4.55
        y = 1.22 + row * 1.26

        add_rounded_rect(slide, x, y, 4.35, 1.08, LIGHT_CARD, BORDER_GRAY, 0.75, 0.08)
        badge = add_rounded_rect(slide, x + 0.16, y + 0.24, 0.58, 0.58, accent, radius=0.18)
        tf = badge.text_frame
        tf.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = tf.paragraphs[0]
        p.alignment = PP_ALIGN.CENTER
        r = p.add_run()
        r.text = num
        r.font.name = "Calibri"
        r.font.size = Pt(15)
        r.font.bold = True
        r.font.color.rgb = WHITE

        add_textbox(slide, x + 0.88, y + 0.14, 3.30, 0.34, heading, font_size=14, bold=True, color=NAVY)
        add_textbox(slide, x + 0.88, y + 0.48, 3.30, 0.52, desc, font_size=10.5, color=SLATE)
    return slide


def update_combined_imaging_slide(
    slide,
    left_logo: Path,
    right_logo: Path,
    soil_fig: Path,
    leaf_fig: Path,
) -> None:
    """Combine Slide 6 (Why look underground / soil depth) & Slide 7 (Leaf & crop capture) onto one slide."""
    clear_slide_shapes(slide)
    apply_standard_chrome(
        slide,
        "Dual-view imaging: underground soil & crop leaf",
        left_logo,
        right_logo,
    )

    # Left Column: Below Ground (Soil Profile)
    add_rounded_rect(slide, 0.55, 0.84, 4.32, 4.24, LIGHT_CARD, BORDER_GRAY, 0.75, 0.05)
    add_rounded_rect(slide, 0.70, 0.94, 4.02, 0.30, NAVY, radius=0.10)
    add_textbox(
        slide, 0.70, 0.94, 4.02, 0.30,
        "BELOW GROUND  ·  BORESCOPE SOIL PROFILE",
        font_size=10, bold=True, color=WHITE, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )
    add_picture_fit(slide, soil_fig, 0.72, 1.30, 3.98, 2.74)
    add_textbox(
        slide, 0.74, 4.10, 3.94, 0.92,
        "• 70%+ of soil info & 60%+ paddy plough pans lie at 15–20 cm.\n"
        "• 0 / 18 reviewed papers image underground across 3+ soil horizons.",
        font_size=10, bold=False, color=BODY_TEXT,
    )

    # Right Column: Above Ground (Crop & Rice Leaf)
    add_rounded_rect(slide, 5.13, 0.84, 4.32, 4.24, MINT_CARD, BORDER_GRAY, 0.75, 0.05)
    add_rounded_rect(slide, 5.28, 0.94, 4.02, 0.30, DARK_GREEN, radius=0.10)
    add_textbox(
        slide, 5.28, 0.94, 4.02, 0.30,
        "ABOVE GROUND  ·  LEAF & CROP VISION CAPTURE",
        font_size=10, bold=True, color=WHITE, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )
    add_picture_fit(slide, leaf_fig, 5.30, 1.30, 3.98, 2.74)
    add_textbox(
        slide, 5.32, 4.10, 3.94, 0.92,
        "• 15–20 cm leaf macro + canopy context under natural daylight.\n"
        "• Auto ROI quantifies lesion severity (%) & links GPS, BMD & soil NPK.",
        font_size=10, bold=False, color=BODY_TEXT,
    )


def update_merged_dataset_slide(slide, left_logo: Path, right_logo: Path) -> None:
    clear_slide_shapes(slide)
    apply_standard_chrome(slide, "Dataset at a glance: existing vs. our field data", left_logo, right_logo)

    kpis = [
        ("8", "soil classes", AMBER_BRIGHT),
        ("2,400", "surface images (planned)", AMBER_BRIGHT),
        ("450", "underground shots (15/30/45 cm)", AMBER_BRIGHT),
        ("4,192", "cleaned SPAS crop records", DARK_GREEN),
    ]
    for i, (num, label, col) in enumerate(kpis):
        x = 0.55 + i * 2.27
        add_rounded_rect(slide, x, 0.84, 2.13, 0.88, LIGHT_CARD, BORDER_GRAY, 0.75, 0.08)
        add_textbox(slide, x, 0.88, 2.13, 0.48, num, font_size=22, bold=True, color=col, align=PP_ALIGN.CENTER)
        add_textbox(slide, x + 0.08, 1.36, 1.97, 0.32, label, font_size=9.5, color=NAVY, align=PP_ALIGN.CENTER)

    add_rounded_rect(slide, 0.55, 1.84, 4.20, 2.74, LIGHT_CARD, BORDER_GRAY, 0.75, 0.06)
    add_rounded_rect(slide, 5.25, 1.84, 4.20, 2.74, MINT_CARD, BORDER_GRAY, 0.75, 0.06)

    add_rounded_rect(slide, 0.76, 1.98, 0.24, 0.24, NAVY, radius=0.20)
    add_textbox(slide, 1.10, 1.93, 3.40, 0.34, "Existing & secondary sources", font_size=14, bold=True, color=NAVY)

    add_rounded_rect(slide, 5.46, 1.98, 0.24, 0.24, AMBER, radius=0.20)
    add_textbox(slide, 5.80, 1.93, 3.45, 0.34, "Our field data (planned)", font_size=14, bold=True, color=DARK_GREEN)

    left_bullets = [
        "• SPAS-Dataset-BD: 4,192 active crop records (from 4,608 raw rows; 72 crops × 64 districts)",
        "• SRDI Soil Fertility Atlas & BARC Fertilizer Guide 2018",
        "• BMD weather data (historical & on-request station records)",
        "• Public leaf datasets: RiceLeafDiseaseBD (9,769) & Dhan-Shomadhan (1,106)",
    ]
    right_bullets = [
        "• Underground borescope images at 15 / 30 / 45 cm (~450)",
        "• Smartphone surface soil & crop photos (~2,400 across 5+ AEZs)",
        "• Lab NPK, pH, organic carbon & soil compaction readings",
        "• Multi-farm rice leaf photos with expert disease + severity labels paired to plot weather & soil",
    ]
    for target_x, lines in [(0.74, left_bullets), (5.44, right_bullets)]:
        tb = slide.shapes.add_textbox(Inches(target_x), Inches(2.36), Inches(3.84), Inches(2.14))
        tf = tb.text_frame
        tf.word_wrap = True
        for j, line in enumerate(lines):
            p = tf.paragraphs[0] if j == 0 else tf.add_paragraph()
            p.space_after = Pt(6)
            r = p.add_run()
            r.text = line
            r.font.name = "Calibri"
            r.font.size = Pt(11)
            r.font.color.rgb = BODY_TEXT

    plus_box = slide.shapes.add_shape(MSO_SHAPE.OVAL, Inches(4.82), Inches(2.96), Inches(0.36), Inches(0.36))
    plus_box.fill.solid()
    plus_box.fill.fore_color.rgb = DARK_GREEN
    plus_box.line.fill.background()
    tf_p = plus_box.text_frame
    tf_p.vertical_anchor = MSO_ANCHOR.MIDDLE
    p_plus = tf_p.paragraphs[0]
    p_plus.alignment = PP_ALIGN.CENTER
    r_plus = p_plus.add_run()
    r_plus.text = "+"
    r_plus.font.size = Pt(16)
    r_plus.font.bold = True
    r_plus.font.color.rgb = WHITE

    add_rounded_rect(slide, 0.55, 4.68, 8.90, 0.44, NAVY, radius=0.08)
    add_textbox(
        slide, 0.72, 4.68, 8.56, 0.44,
        "Existing sources capture national crop & climate baselines; our field data adds subsurface + leaf vision paired to lab NPK and BMD weather.",
        font_size=10.5, bold=True, color=WHITE, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )


def build_model_comparison_slide(
    prs: Presentation,
    left_logo: Path,
    right_logo: Path,
    compact_cv_chart: Path,
):
    """Slide 10: Existing Baselines vs. Our Yield-Offset RandomForest Approach + 5-Fold CV Chart."""
    slide = new_blank_slide(prs)
    apply_standard_chrome(
        slide,
        "Yield model: existing baselines vs. our approach",
        left_logo,
        right_logo,
    )

    # Left card 1: What Existing Work & Baselines Do
    add_rounded_rect(slide, 0.55, 0.86, 3.85, 1.92, LIGHT_CARD, BORDER_GRAY, 0.75, 0.06)
    add_rounded_rect(slide, 0.68, 0.96, 3.59, 0.28, NAVY, radius=0.10)
    add_textbox(
        slide, 0.68, 0.96, 3.59, 0.28,
        "EXISTING WORK & STANDARD BASELINES",
        font_size=9.5, bold=True, color=WHITE, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )
    add_textbox(
        slide, 0.68, 1.30, 3.59, 1.42,
        "• Often train raw-target Linear (Ridge R² = 0.8718, RMSE = 24.1k) or direct Tree models (Raw RF R² = 0.9179, RMSE = 18.8k).\n"
        "• Limitation: SPAS production spans 6 orders (0 to 1.08M); direct trees waste splits fitting Area staircases and flat-line on large districts, while raw logs blow up.",
        font_size=10, color=BODY_TEXT,
    )

    # Left card 2: What Our Model Does Better
    add_rounded_rect(slide, 0.55, 2.90, 3.85, 2.18, MINT_CARD, BORDER_GRAY, 0.75, 0.06)
    add_rounded_rect(slide, 0.68, 3.00, 3.59, 0.28, DARK_GREEN, radius=0.10)
    add_textbox(
        slide, 0.68, 3.00, 3.59, 0.28,
        "OUR MODEL: YIELD-OFFSET RANDOMFOREST",
        font_size=9.5, bold=True, color=WHITE, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )
    add_textbox(
        slide, 0.68, 3.34, 3.59, 1.68,
        "1. Domain Cleaning: Fixed 4,608 inverted RH headers, removed 416 #DIV/0! rows, imputed #REF!, & excluded AP Ratio leakage.\n"
        "2. Offset Learning: Predicts log1p(Production / Area) yield rate and scales back by Area × expm1(RF_yield).\n"
        "3. Gain: CV R² jumps to 0.9763 & RMSE drops >56% (10.39k vs. 24.11k Raw Ridge).",
        font_size=10, color=BODY_TEXT,
    )

    # Right side: Compact 5-fold CV Benchmark Chart
    add_rounded_rect(slide, 4.54, 0.86, 4.91, 4.22, WHITE, BORDER_GRAY, 0.75, 0.04)
    add_picture_fit(slide, compact_cv_chart, 4.60, 0.92, 4.79, 4.10)
    return slide


def build_condensed_results_slide(
    prs: Presentation,
    left_logo: Path,
    right_logo: Path,
    test_chart: Path,
):
    """Slide 11: Held-out Test Results, Feature Drivers, EDA & Performance Gains."""
    slide = new_blank_slide(prs)
    apply_standard_chrome(
        slide,
        "Model results & key performance gains",
        left_logo,
        right_logo,
    )

    # Top KPI Strip showing gains over baselines
    kpis = [
        ("0.9769", "Held-out Test R² (+10.5 pts vs. Raw Ridge)", DARK_GREEN),
        ("10,461", "Test RMSE (-56.6% error vs. 24.1k baseline)", DARK_GREEN),
        ("2,832", "Test MAE (83.9% within 2× across n = 839)", EMERALD),
        ("0.9%–2.2%", "Top rice & maize errors (Kishoreganj Boro / Dinajpur)", NAVY),
    ]
    for i, (val, desc, col) in enumerate(kpis):
        x = 0.55 + i * 2.27
        add_rounded_rect(slide, x, 0.82, 2.13, 0.82, LIGHT_CARD, BORDER_GRAY, 0.75, 0.08)
        add_textbox(slide, x, 0.84, 2.13, 0.40, val, font_size=19, bold=True, color=col, align=PP_ALIGN.CENTER)
        add_textbox(slide, x + 0.06, 1.24, 2.01, 0.36, desc, font_size=8.8, color=SLATE, align=PP_ALIGN.CENTER)

    # Left: Actual vs Predicted + Residual Histogram Chart
    add_rounded_rect(slide, 0.55, 1.74, 5.95, 3.34, WHITE, BORDER_GRAY, 0.75, 0.04)
    add_picture_fit(slide, test_chart, 0.60, 1.79, 5.85, 3.24)

    # Right: Compact Insights Column (Dataset + Drivers + Why Ours Excels)
    cards = [
        (
            "Dataset Coverage (72 Crops)",
            "4,192 active rows across 64 districts; Boro (19.9M), Aman (14.4M) & Jute (7.7M) lead output; Rabi is 43.9%.",
            NAVY,
        ),
        (
            "Key Predictive Drivers",
            "Area sets farm scale (ΔR² = 10.60); Temp_Range (0.483), Humidity_Range (0.079), Crop Name & Transplant drive yield.",
            EMERALD,
        ),
        (
            "Superior Scale Generalization",
            "Eliminates high-end saturation on 400k–663k acre districts while keeping balanced log-accuracy across small crops.",
            AMBER,
        ),
    ]
    for idx, (heading, body, accent) in enumerate(cards):
        y = 1.74 + idx * 1.14
        add_rounded_rect(slide, 6.62, y, 2.83, 1.04, LIGHT_CARD, BORDER_GRAY, 0.75, 0.06)
        add_rect(slide, 6.62, y + 0.08, 0.07, 0.88, accent)
        add_textbox(slide, 6.76, y + 0.06, 2.62, 0.28, heading, font_size=11, bold=True, color=NAVY)
        add_textbox(slide, 6.76, y + 0.34, 2.62, 0.66, body, font_size=9.2, color=SLATE)

    return slide


def update_research_gaps_slide(slide, left_logo: Path, right_logo: Path) -> None:
    clear_slide_shapes(slide)
    apply_standard_chrome(slide, "Research gaps across smart agriculture", left_logo, right_logo)

    gaps = [
        ("1", "Subsurface soil blindness", "0/18 reviewed vision studies image underground; surface photos miss compacted plough pans (15–20 cm).", AMBER),
        ("2", "Weak cross-farm disease transfer", "Bangladeshi rice classifiers drop ~39% macro-F1 (0.72 → 0.44) when tested on unseen farms and lighting.", NAVY),
        ("3", "Tabular crop data quality & skew", "Public SPAS tables have #DIV/0!, #REF!, swapped humidity headers, and 6-order skew that hurt naive models.", DARK_GREEN),
        ("4", "Weak weather & plot pairing", "Existing forecast studies rely on synthetic weather or random 80/20 splits without real plot-level synchronization.", AZURE),
        ("5", "Subjective disease severity labels", "Visual 3-level ratings vary across raters without automated lesion-area (%) segmentation.", AMBER),
        ("6", "Sensor cost & Bangla UX gap", "Hardware NPK probes remain costly for smallholders; few platforms provide offline, voice-first Bangla guidance.", EMERALD),
    ]

    for idx, (num, heading, body, col) in enumerate(gaps):
        c = idx % 3
        r = idx // 3
        x = 0.55 + c * 3.02
        y = 0.88 + r * 1.80

        add_rounded_rect(slide, x, y, 2.86, 1.66, LIGHT_CARD, BORDER_GRAY, 0.75, 0.06)
        badge = add_rounded_rect(slide, x + 0.14, y + 0.14, 0.34, 0.34, col, radius=0.20)
        tf_b = badge.text_frame
        tf_b.vertical_anchor = MSO_ANCHOR.MIDDLE
        pb = tf_b.paragraphs[0]
        pb.alignment = PP_ALIGN.CENTER
        rb = pb.add_run()
        rb.text = num
        rb.font.size = Pt(12)
        rb.font.bold = True
        rb.font.color.rgb = WHITE

        add_textbox(slide, x + 0.56, y + 0.12, 2.18, 0.44, heading, font_size=12, bold=True, color=NAVY)
        add_textbox(slide, x + 0.14, y + 0.62, 2.58, 0.96, body, font_size=10, color=SLATE)

    add_rounded_rect(slide, 0.55, 4.54, 8.90, 0.54, NAVY, radius=0.06)
    add_textbox(
        slide, 0.72, 4.54, 8.56, 0.54,
        "Our contribution: bridges subsurface + leaf imaging, plot-matched BMD weather, cleaned Yield-Offset ML (R² = 0.9769), and voice-ready Bangla UX.",
        font_size=10.5, bold=True, color=SOFT_GOLD_TEXT, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )


def build_video_demo_slide(prs: Presentation, left_logo: Path, right_logo: Path, video_path: Path, poster_path: Path):
    slide = new_blank_slide(prs)
    apply_standard_chrome(slide, "Live prototype & field demo", left_logo, right_logo)

    add_rounded_rect(slide, 0.55, 0.80, 8.90, 0.34, MINT_CARD, BORDER_GRAY, 0.75, 0.08)
    add_textbox(
        slide, 0.70, 0.80, 8.60, 0.34,
        "PROTOTYPE WALKTHROUGH (55s)  ·  BILINGUAL FARMER DASHBOARD, AI SOIL & LEAF ADVISORY",
        font_size=10, bold=True, color=DARK_GREEN, align=PP_ALIGN.CENTER, valign=MSO_ANCHOR.MIDDLE,
    )

    add_rounded_rect(slide, 1.54, 1.20, 6.92, 3.88, NAVY, radius=0.03)
    slide.shapes.add_movie(
        str(video_path),
        Inches(1.64),
        Inches(1.25),
        Inches(6.72),
        Inches(3.78),
        poster_frame_image=str(poster_path),
        mime_type="video/mp4",
    )
    return slide


def update_slide_3_yield_note(slide) -> None:
    for sh in slide.shapes:
        if sh.has_text_frame and "Yield estimation" in sh.text:
            for p in sh.text_frame.paragraphs:
                for r in p.runs:
                    if "experimental" in r.text:
                        r.text = r.text.replace("experimental", "SPAS ML model (CV R² = 0.976, Test R² = 0.977)")


def remove_slides_by_indices(prs: Presentation, indices_0based: list[int]) -> None:
    for idx in sorted(indices_0based, reverse=True):
        sldIdLst = prs.slides._sldIdLst
        sldId = sldIdLst[idx]
        rId = sldId.rId
        prs.part.drop_rel(rId)
        sldIdLst.remove(sldId)


def set_slide_footer_number(slide, number_str: str) -> None:
    for sh in slide.shapes:
        if sh.has_text_frame and sh.top >= Inches(5.10) and sh.left >= Inches(8.5):
            for p in sh.text_frame.paragraphs:
                if p.runs:
                    p.runs[0].text = number_str
                    for r in p.runs[1:]:
                        r.text = ""
                else:
                    p.text = number_str


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    slides_dir = root / "slides"
    charts_dir = root / "artifacts" / "charts"

    src_pptx = slides_dir / "AgriSmart_BD_3min_Presentation_5 (1).pptx"
    out_pptx = slides_dir / "AgriSmart_BD_Updated_v2.pptx"
    video_path = slides_dir / "WhatsApp Video 2026-12-02 at 12.16.23 PM.mp4"
    poster_path = slides_dir / "video_poster_frame.png"

    prs = Presentation(str(src_pptx))
    tmp_dir = slides_dir / "_chrome_tmp"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    left_logo, right_logo = extract_chrome_logos(prs, tmp_dir)

    update_slide_3_yield_note(prs.slides[2])
    update_combined_imaging_slide(
        prs.slides[5],
        left_logo,
        right_logo,
        charts_dir / "fig_soil_depth_crop.png",
        charts_dir / "fig_leaf_crop_capture.png",
    )
    update_merged_dataset_slide(prs.slides[10], left_logo, right_logo)
    update_research_gaps_slide(prs.slides[11], left_logo, right_logo)

    kept_refs = {
        "title": prs.slides._sldIdLst[0],
        "platform": prs.slides._sldIdLst[2],
        "arch": prs.slides._sldIdLst[3],
        "innovation": prs.slides._sldIdLst[4],
        "dual_imaging": prs.slides._sldIdLst[5],
        "end_to_end": prs.slides._sldIdLst[7],
        "farmer_use": prs.slides._sldIdLst[8],
        "merged_data": prs.slides._sldIdLst[10],
        "gaps": prs.slides._sldIdLst[11],
        "impact": prs.slides._sldIdLst[12],
        "thank_you": prs.slides._sldIdLst[13],
    }

    build_outline_slide(prs, left_logo, right_logo)
    ref_outline = prs.slides._sldIdLst[-1]

    build_model_comparison_slide(prs, left_logo, right_logo, charts_dir / "02_compact_cv_comparison.png")
    ref_model_cmp = prs.slides._sldIdLst[-1]

    build_condensed_results_slide(prs, left_logo, right_logo, charts_dir / "03_test_actual_vs_predicted.png")
    ref_results = prs.slides._sldIdLst[-1]

    build_video_demo_slide(prs, left_logo, right_logo, video_path, poster_path)
    ref_video = prs.slides._sldIdLst[-1]

    # Remove old idx 1 (Bangladesh first), idx 6 (Underground image capture), idx 9 (old baked Dataset slide)
    remove_slides_by_indices(prs, [1, 6, 9])

    desired_order = [
        kept_refs["title"],
        ref_outline,
        kept_refs["platform"],
        kept_refs["arch"],
        kept_refs["innovation"],
        kept_refs["dual_imaging"],
        kept_refs["end_to_end"],
        kept_refs["farmer_use"],
        kept_refs["merged_data"],
        ref_model_cmp,
        ref_results,
        kept_refs["gaps"],
        kept_refs["impact"],
        ref_video,
        kept_refs["thank_you"],
    ]

    sldIdLst = prs.slides._sldIdLst
    for el in list(sldIdLst):
        sldIdLst.remove(el)
    for el in desired_order:
        sldIdLst.append(el)

    total = len(prs.slides)
    for i, slide in enumerate(prs.slides, start=1):
        if i == 1 or i == total:
            continue
        set_slide_footer_number(slide, str(i))

    prs.save(str(out_pptx))
    print(f"Saved concise {total}-slide deck to: {out_pptx}")


if __name__ == "__main__":
    main()
