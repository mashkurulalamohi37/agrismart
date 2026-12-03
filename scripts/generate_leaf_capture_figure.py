"""Generate a crisp flat-vector style Rice & Crop Leaf Image Capture diagram
matching the visual aesthetic of the PPTX soil-profile diagram (Slide 6/7)."""

from __future__ import annotations

from pathlib import Path
import matplotlib.pyplot as plt
import matplotlib.patches as patches
from matplotlib.path import Path as MplPath
import numpy as np

# Match existing PPTX Slide 6/7 vector illustration palette
SKY_BG = "#DFF1FE"
SOIL_TOP = "#4E342E"
SOIL_SUB = "#6D4C41"
LEAF_DARK = "#1B5E20"
LEAF_MID = "#2E7D32"
LEAF_LIGHT = "#43A047"
LESION_BROWN = "#8D4004"
LESION_GOLD = "#F59E0B"
NAVY = "#11243B"
NAVY_MID = "#1B3350"
AMBER = "#E07B1F"
WHITE = "#FFFFFF"
MUTED_TEXT = "#CBD5E1"


def add_pill(ax, x, y, w, h, color, title, subtitle=None, radius=0.04, title_size=11, sub_size=8.5):
    box = patches.FancyBboxPatch(
        (x, y),
        w,
        h,
        boxstyle=f"round,pad=0,rounding_size={radius}",
        facecolor=color,
        edgecolor="none",
        zorder=8,
    )
    ax.add_patch(box)
    if subtitle:
        ax.text(
            x + 0.03,
            y + h * 0.65,
            title,
            color=WHITE,
            fontsize=title_size,
            fontweight="bold",
            va="center",
            ha="left",
            zorder=9,
        )
        ax.text(
            x + 0.03,
            y + h * 0.28,
            subtitle,
            color=MUTED_TEXT,
            fontsize=sub_size,
            va="center",
            ha="left",
            zorder=9,
        )
    else:
        ax.text(
            x + w / 2,
            y + h / 2,
            title,
            color=WHITE,
            fontsize=title_size,
            fontweight="bold",
            va="center",
            ha="center",
            zorder=9,
        )


def draw_rice_blade(ax, x0, y0, ctrl_x, ctrl_y, x1, y1, width=0.025, color=LEAF_MID, zorder=3):
    verts = [(x0, y0), (ctrl_x, ctrl_y), (x1, y1)]
    codes = [MplPath.MOVETO, MplPath.CURVE3, MplPath.CURVE3]
    path = MplPath(verts, codes)
    patch = patches.PathPatch(
        path,
        facecolor="none",
        edgecolor=color,
        lw=width * 320,
        capstyle="round",
        zorder=zorder,
    )
    ax.add_patch(patch)


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    out_path = root / "artifacts" / "charts" / "fig_leaf_crop_capture.png"
    out_path.parent.mkdir(parents=True, exist_ok=True)

    fig, ax = plt.subplots(figsize=(6.4, 6.4), dpi=300)
    fig.patch.set_facecolor(SKY_BG)
    ax.set_facecolor(SKY_BG)
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")

    # Background sky & paddy ground horizon
    ax.add_patch(patches.Rectangle((0, 0), 1, 0.14, facecolor=SOIL_TOP, zorder=1))
    ax.add_patch(patches.Rectangle((0, 0), 1, 0.06, facecolor=SOIL_SUB, zorder=1))
    # Paddy grass horizon bar
    ax.add_patch(patches.Rectangle((0, 0.14), 1, 0.025, facecolor=LEAF_LIGHT, alpha=0.85, zorder=2))

    # Top pill badges matching "Why look underground?" style
    add_pill(ax, 0.04, 0.90, 0.43, 0.065, NAVY, "Canopy view: field context", radius=0.018, title_size=10.5)
    add_pill(ax, 0.50, 0.90, 0.46, 0.065, AMBER, "Leaf close-up: lesion + ROI", radius=0.018, title_size=10.5)

    # Background rice stalks in paddy field
    stalk_xs = [0.08, 0.12, 0.17, 0.22, 0.28, 0.34, 0.41, 0.46]
    for i, sx in enumerate(stalk_xs):
        draw_rice_blade(ax, sx, 0.14, sx - 0.03, 0.36 + (i % 3) * 0.04, sx - 0.09, 0.48 + (i % 2) * 0.05, width=0.016, color=LEAF_DARK if i % 2 == 0 else LEAF_MID)
        draw_rice_blade(ax, sx, 0.14, sx + 0.04, 0.38 + (i % 2) * 0.05, sx + 0.10, 0.50 + (i % 3) * 0.04, width=0.016, color=LEAF_MID if i % 2 == 0 else LEAF_LIGHT)

    # Main hero rice plant (center-left) with a prominent diseased leaf blade
    draw_rice_blade(ax, 0.26, 0.14, 0.24, 0.45, 0.14, 0.66, width=0.024, color=LEAF_DARK, zorder=3)
    draw_rice_blade(ax, 0.27, 0.14, 0.29, 0.48, 0.32, 0.72, width=0.022, color=LEAF_LIGHT, zorder=3)
    # Hero arching leaf blade extending toward camera frame
    verts_hero = [(0.26, 0.16), (0.31, 0.52), (0.56, 0.58)]
    path_hero = MplPath(verts_hero, [MplPath.MOVETO, MplPath.CURVE3, MplPath.CURVE3])
    ax.add_patch(
        patches.PathPatch(
            path_hero,
            facecolor="none",
            edgecolor=LEAF_MID,
            lw=16,
            capstyle="round",
            zorder=4,
        )
    )
    # Central midrib vein on hero leaf
    ax.add_patch(
        patches.PathPatch(
            path_hero,
            facecolor="none",
            edgecolor="#86EFAC",
            lw=1.6,
            alpha=0.75,
            zorder=4.5,
        )
    )

    # Disease lesions (brown spot / blast) on the hero rice leaf
    lesions = [(0.38, 0.51, 0.024, 0.012, 22), (0.43, 0.545, 0.028, 0.013, 15), (0.49, 0.565, 0.022, 0.011, 10)]
    for lx, ly, lw, lh, ang in lesions:
        ax.add_patch(patches.Ellipse((lx, ly), lw * 1.45, lh * 1.55, angle=ang, facecolor=LESION_GOLD, alpha=0.85, zorder=5))
        ax.add_patch(patches.Ellipse((lx, ly), lw, lh, angle=ang, facecolor=LESION_BROWN, zorder=5.2))

    # Smartphone capturing leaf photo cleanly aligned above hero leaf ROI box
    phone_x, phone_y, phone_w, phone_h = 0.355, 0.67, 0.17, 0.195
    phone_body = patches.FancyBboxPatch(
        (phone_x, phone_y),
        phone_w,
        phone_h,
        boxstyle="round,pad=0,rounding_size=0.022",
        facecolor=NAVY,
        edgecolor="#091524",
        linewidth=2.0,
        zorder=7,
    )
    ax.add_patch(phone_body)
    # Phone screen
    screen = patches.FancyBboxPatch(
        (phone_x + 0.012, phone_y + 0.020),
        phone_w - 0.024,
        phone_h - 0.040,
        boxstyle="round,pad=0,rounding_size=0.012",
        facecolor="#16324F",
        edgecolor="none",
        zorder=7.2,
    )
    ax.add_patch(screen)
    # Mini leaf inside camera viewfinder + amber focus brackets
    ax.plot([phone_x + 0.03, phone_x + 0.14], [phone_y + 0.075, phone_y + 0.125], color=LEAF_LIGHT, lw=6, solid_capstyle="round", zorder=7.4)
    ax.scatter([phone_x + 0.07, phone_x + 0.105], [phone_y + 0.095, phone_y + 0.11], s=32, color=AMBER, zorder=7.6)
    ax.add_patch(
        patches.Rectangle(
            (phone_x + 0.045, phone_y + 0.068),
            0.08,
            0.065,
            facecolor="none",
            edgecolor=LESION_GOLD,
            lw=1.4,
            linestyle="--",
            zorder=7.7,
        )
    )
    ax.text(phone_x + phone_w / 2, phone_y + 0.034, "AUTO ROI", color=LESION_GOLD, fontsize=6.5, fontweight="bold", ha="center", zorder=7.8)

    # Camera FOV dashed cone cleanly connecting phone base to top corners of ROI box
    roi_x, roi_y, roi_w, roi_h = 0.34, 0.455, 0.20, 0.145
    ax.add_patch(
        patches.Rectangle(
            (roi_x, roi_y),
            roi_w,
            roi_h,
            facecolor="none",
            edgecolor=AMBER,
            linewidth=2.0,
            linestyle="--",
            zorder=6,
        )
    )
    ax.plot([phone_x + 0.025, roi_x], [phone_y + 0.01, roi_y + roi_h], color=NAVY, lw=1.3, ls=":", zorder=5.5)
    ax.plot([phone_x + phone_w - 0.025, roi_x + roi_w], [phone_y + 0.01, roi_y + roi_h], color=NAVY, lw=1.3, ls=":", zorder=5.5)

    # Distance ruler callout ("15-20 cm") cleanly to the right of the FOV cone
    ax.annotate(
        "",
        xy=(0.56, 0.595),
        xytext=(0.56, 0.675),
        arrowprops=dict(arrowstyle="<->", color=NAVY, lw=1.5),
        zorder=8,
    )
    ax.text(0.578, 0.635, "15–20 cm", color=NAVY, fontsize=9, fontweight="bold", ha="left", va="center", zorder=8)

    # Three crisp stacked info cards on the lower-right matching Slide 7's 15cm/30cm/45cm cards!
    cards = [
        (0.50, 0.42, "1. Leaf ROI zoom", "brown spot · blast severity", True),
        (0.50, 0.29, "2. Light & angle check", "3 field conditions · diffuse", False),
        (0.50, 0.16, "3. Plot context link", "GPS · BMD weather · soil NPK", False),
    ]
    for cx, cy, title, sub, highlight in cards:
        add_pill(
            ax,
            cx,
            cy,
            0.46,
            0.10,
            NAVY if not highlight else NAVY_MID,
            title,
            sub,
            radius=0.02,
            title_size=10,
            sub_size=8.2,
        )
        # Small color indicator strip/dot on left of card
        ax.add_patch(
            patches.Circle(
                (cx - 0.025, cy + 0.05),
                0.012,
                facecolor=AMBER if highlight else LEAF_MID,
                edgecolor=WHITE,
                lw=1.5,
                zorder=9,
            )
        )
        # Connector line from ROI box / plant to cards
        ax.plot([0.475, 0.475], [0.21, 0.47], color=WHITE, lw=1.8, alpha=0.8, zorder=7)

    # Sunlight icon badge in upper-left sky
    sun_x, sun_y = 0.12, 0.78
    ax.add_patch(patches.Circle((sun_x, sun_y), 0.032, facecolor=LESION_GOLD, edgecolor=WHITE, lw=1.5, zorder=6))
    ax.text(sun_x + 0.048, sun_y, "Natural\ndaylight", color=NAVY, fontsize=8.5, fontweight="bold", va="center", zorder=6)

    fig.subplots_adjust(left=0, right=1, top=1, bottom=0)
    fig.savefig(out_path, dpi=300, facecolor=SKY_BG)
    plt.close(fig)
    print(f"Saved leaf/crop capture figure to {out_path}")


if __name__ == "__main__":
    main()
