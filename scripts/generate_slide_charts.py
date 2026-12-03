"""Generate slide-ready 300-DPI PNG charts matching AgriSmart-BD's color palette."""

from __future__ import annotations

import json
from pathlib import Path

import matplotlib.pyplot as plt
import matplotlib.ticker as mtick
import numpy as np
import pandas as pd

# AgriSmart-BD Precision Agritech Palette (from DESIGN.md)
DEEP_FOREST = "#1B5E20"
EMERALD = "#2E7D32"
MINT = "#10B981"
SUBTLE_MINT = "#ECFDF5"
HARVEST_GOLD = "#F59E0B"
AMBER = "#D97706"
AZURE = "#0284C7"
CHARCOAL = "#0F172A"
SLATE = "#475569"
MUTED = "#94A3B8"
BORDER = "#E2E8F0"
CANVAS = "#FFFFFF"

SEASON_COLORS = {
    "Rabi": DEEP_FOREST,
    "Kharif 2": AZURE,
    "Kharif 1": HARVEST_GOLD,
}


def apply_slide_style() -> None:
    plt.rcParams.update(
        {
            "figure.facecolor": CANVAS,
            "axes.facecolor": CANVAS,
            "axes.edgecolor": BORDER,
            "axes.linewidth": 1.0,
            "axes.titlesize": 14,
            "axes.titleweight": "bold",
            "axes.titlecolor": CHARCOAL,
            "axes.labelsize": 11,
            "axes.labelweight": "semibold",
            "axes.labelcolor": CHARCOAL,
            "xtick.color": SLATE,
            "ytick.color": CHARCOAL,
            "xtick.labelsize": 10,
            "ytick.labelsize": 10,
            "font.family": "sans-serif",
            "font.sans-serif": ["Segoe UI", "DejaVu Sans", "Arial"],
            "grid.color": BORDER,
            "grid.linestyle": "--",
            "grid.linewidth": 0.7,
        }
    )


def style_axes(ax: plt.Axes, grid_axis: str = "x") -> None:
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)
    ax.grid(axis=grid_axis, alpha=0.8, zorder=0)
    ax.set_axisbelow(True)


def chart_01_dataset_overview(df_clean: pd.DataFrame, summary: dict, out_dir: Path) -> Path:
    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(13.5, 6.2), gridspec_kw={"width_ratios": [1.45, 1.0]}
    )
    fig.subplots_adjust(wspace=0.30, top=0.82, bottom=0.14, left=0.16, right=0.96)

    # Panel 1: Top 10 Crops by Total Production
    top_crops = (
        df_clean.groupby("Crop Name")["Production"].sum().sort_values(ascending=False).head(10)
    )[::-1]
    vals_m = top_crops.values / 1e6
    colors = [DEEP_FOREST if i >= len(vals_m) - 3 else MINT for i in range(len(vals_m))]
    bars = ax1.barh(top_crops.index, vals_m, color=colors, height=0.66, zorder=3)
    style_axes(ax1, "x")
    ax1.set_xlabel("Total Production (Million Units / Tons)")
    ax1.set_title("Top 10 Crops by Total Production", loc="left", pad=10)
    ax1.set_xlim(0, vals_m.max() * 1.18)
    for bar, v in zip(bars, vals_m):
        ax1.text(
            v + vals_m.max() * 0.02,
            bar.get_y() + bar.get_height() / 2,
            f"{v:.2f}M",
            va="center",
            fontsize=9.5,
            fontweight="semibold",
            color=CHARCOAL,
        )

    # Panel 2: Seasonal Breakdown (Production Share + Active Row Counts)
    season_agg = (
        df_clean.groupby("Season")
        .agg(total_prod=("Production", "sum"), rows=("Production", "count"))
        .sort_values("total_prod", ascending=False)
    )
    s_names = list(season_agg.index)
    s_prod_m = season_agg["total_prod"].to_numpy() / 1e6
    s_rows = season_agg["rows"].to_numpy()
    s_pct = s_prod_m / s_prod_m.sum() * 100.0
    s_cols = [SEASON_COLORS.get(s, SLATE) for s in s_names]

    bars2 = ax2.bar(s_names, s_prod_m, color=s_cols, width=0.52, zorder=3)
    style_axes(ax2, "y")
    ax2.set_ylabel("Total Production (Million Units)")
    ax2.set_title("Seasonal Production Distribution", loc="left", pad=10)
    ax2.set_ylim(0, s_prod_m.max() * 1.26)
    for bar, val, pct, n_rows in zip(bars2, s_prod_m, s_pct, s_rows):
        ax2.text(
            bar.get_x() + bar.get_width() / 2,
            val + s_prod_m.max() * 0.03,
            f"{val:.2f}M ({pct:.1f}%)\nn = {n_rows:,} rows",
            ha="center",
            va="bottom",
            fontsize=9.5,
            fontweight="semibold",
            color=CHARCOAL,
        )

    raw_rows = summary["cleaning_stats"]["raw_rows"]
    clean_rows = summary["cleaning_stats"]["clean_rows"]
    fig.suptitle(
        "SPAS-Dataset-BD Overview: Crop & Seasonal Production Profile",
        fontsize=17,
        fontweight="bold",
        color=CHARCOAL,
        x=0.04,
        ha="left",
        y=0.96,
    )
    fig.text(
        0.04,
        0.90,
        f"72 crops across 64 Bangladesh districts  |  {clean_rows:,} active cultivation records (from {raw_rows:,} raw rows; 416 Area = 0 rows excluded)",
        fontsize=10.5,
        color=SLATE,
    )
    out = out_dir / "01_dataset_overview_eda.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def chart_02_model_comparison(cv_df: pd.DataFrame, out_dir: Path) -> Path:
    df_plot = cv_df.sort_values("cv_r2_mean", ascending=True).reset_index(drop=True)
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13.8, 6.4), sharey=True)
    fig.subplots_adjust(wspace=0.10, top=0.81, bottom=0.13, left=0.25, right=0.96)

    is_best = df_plot["model"] == "Yield-Offset RandomForest"
    is_offset = df_plot["model"].str.startswith("Yield-Offset")

    colors_r2 = [
        DEEP_FOREST if b else (MINT if o else MUTED)
        for b, o in zip(is_best, is_offset)
    ]

    # Left: R2
    bars1 = ax1.barh(
        df_plot["model"],
        df_plot["cv_r2_mean"],
        xerr=df_plot["cv_r2_std"],
        color=colors_r2,
        height=0.64,
        error_kw={"ecolor": CHARCOAL, "elinewidth": 1.1, "capsize": 3},
        zorder=3,
    )
    style_axes(ax1, "x")
    ax1.set_xlim(0.80, 1.015)
    ax1.set_xlabel("5-Fold CV R² (Higher is Better)")
    ax1.set_title("Explained Variance (R² ± 1 SD)", loc="left", pad=10)
    for idx, (bar, r2) in enumerate(zip(bars1, df_plot["cv_r2_mean"])):
        weight = "bold" if is_best.iloc[idx] else "normal"
        col = DEEP_FOREST if is_best.iloc[idx] else CHARCOAL
        ax1.text(
            r2 + df_plot["cv_r2_std"].iloc[idx] + 0.004,
            bar.get_y() + bar.get_height() / 2,
            f"{r2:.4f}",
            va="center",
            fontsize=9.5,
            fontweight=weight,
            color=col,
        )

    # Bold winner label on y-axis
    for tick, b in zip(ax1.get_yticklabels(), is_best):
        if b:
            tick.set_fontweight("bold")
            tick.set_color(DEEP_FOREST)

    # Right: RMSE
    colors_rmse = [
        DEEP_FOREST if b else (AZURE if o else MUTED)
        for b, o in zip(is_best, is_offset)
    ]
    bars2 = ax2.barh(
        df_plot["model"],
        df_plot["cv_rmse_mean"] / 1000.0,
        color=colors_rmse,
        height=0.64,
        zorder=3,
    )
    style_axes(ax2, "x")
    ax2.set_xlim(0, (df_plot["cv_rmse_mean"].max() / 1000.0) * 1.18)
    ax2.set_xlabel("5-Fold CV RMSE (Thousand Units, Lower is Better)")
    ax2.set_title("Root Mean Squared Error (RMSE)", loc="left", pad=10)
    for idx, (bar, rmse_k) in enumerate(zip(bars2, df_plot["cv_rmse_mean"] / 1000.0)):
        weight = "bold" if is_best.iloc[idx] else "normal"
        col = DEEP_FOREST if is_best.iloc[idx] else CHARCOAL
        ax2.text(
            rmse_k + 0.45,
            bar.get_y() + bar.get_height() / 2,
            f"{rmse_k:.2f}k",
            va="center",
            fontsize=9.5,
            fontweight=weight,
            color=col,
        )

    fig.suptitle(
        "Model Selection: 5-Fold Stratified Cross-Validation Benchmark",
        fontsize=17,
        fontweight="bold",
        color=CHARCOAL,
        x=0.04,
        ha="left",
        y=0.96,
    )
    fig.text(
        0.04,
        0.90,
        "Yield-Offset models (Area × predicted yield rate) cut RMSE by >55% vs. baseline; Yield-Offset RandomForest wins (R² = 0.9763)",
        fontsize=10.5,
        color=SLATE,
    )
    out = out_dir / "02_model_benchmark_cv.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def chart_03_test_performance(pred_df: pd.DataFrame, summary: dict, out_dir: Path) -> Path:
    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(13.5, 6.2), gridspec_kw={"width_ratios": [1.35, 1.0]}
    )
    fig.subplots_adjust(wspace=0.26, top=0.81, bottom=0.14, left=0.08, right=0.96)

    # Filter strictly positive for log-log display
    pos = pred_df[(pred_df["Actual_Production"] > 0) & (pred_df["Predicted_Production"] > 0)].copy()

    for season in ["Rabi", "Kharif 2", "Kharif 1"]:
        sub = pos[pos["Season"] == season]
        ax1.scatter(
            sub["Actual_Production"],
            sub["Predicted_Production"],
            s=28,
            alpha=0.72,
            color=SEASON_COLORS[season],
            edgecolors="white",
            linewidths=0.4,
            label=f"{season} (n={len(sub)})",
            zorder=3,
        )

    lims = [0.8, max(pos["Actual_Production"].max(), pos["Predicted_Production"].max()) * 1.6]
    ax1.plot(lims, lims, "--", color=CHARCOAL, linewidth=1.4, label="Perfect Fit (y = x)", zorder=4)
    ax1.set_xscale("log")
    ax1.set_yscale("log")
    ax1.set_xlim(lims)
    ax1.set_ylim(lims)
    style_axes(ax1, "both")
    ax1.set_xlabel("Actual Production (log scale)")
    ax1.set_ylabel("Predicted Production (log scale)")
    ax1.set_title("Held-Out Test Set: Actual vs. Predicted", loc="left", pad=10)
    ax1.legend(loc="lower right", frameon=True, facecolor=CANVAS, edgecolor=BORDER, fontsize=9)

    m = summary["test_production_metrics"]
    kpi_text = (
        f"Test R²      = {m['r2']:.4f}\n"
        f"Test RMSE  = {m['rmse']:,.1f}\n"
        f"Test MAE   = {m['mae']:,.1f}\n"
        f"Test RMSLE = {m['rmsle']:.4f}\n"
        f"Test Size  = {summary['test_rows']:,} rows"
    )
    ax1.text(
        0.04,
        0.95,
        kpi_text,
        transform=ax1.transAxes,
        va="top",
        ha="left",
        fontsize=9.5,
        family="monospace",
        color=CHARCOAL,
        bbox=dict(boxstyle="round,pad=0.55", facecolor=SUBTLE_MINT, edgecolor=EMERALD, linewidth=1.2),
        zorder=5,
    )

    # Panel 2: Log10 Prediction Ratio Residual Distribution
    log_err = np.log10(pos["Predicted_Production"] / pos["Actual_Production"])
    clipped = np.clip(log_err, -1.5, 1.5)
    ax2.hist(clipped, bins=36, color=EMERALD, alpha=0.85, edgecolor="white", linewidth=0.6, zorder=3)
    ax2.axvline(0.0, color=CHARCOAL, linestyle="--", linewidth=1.4, label="Zero Error (1.0×)", zorder=4)
    med_err = float(np.median(log_err))
    ax2.axvline(med_err, color=AMBER, linestyle="-", linewidth=1.6, label=f"Median ({med_err:+.3f})", zorder=4)
    style_axes(ax2, "y")
    ax2.set_xlabel("Log10 Prediction Ratio: log10(Predicted / Actual)")
    ax2.set_ylabel("Number of Test Records")
    ax2.set_title("Scale-Invariant Residual Distribution", loc="left", pad=10)
    ax2.legend(loc="upper right", frameon=True, facecolor=CANVAS, edgecolor=BORDER, fontsize=9)

    within_2x = float((np.abs(log_err) <= np.log10(2.0)).mean() * 100.0)
    ax2.text(
        0.04,
        0.95,
        f"{within_2x:.1f}% of test predictions\nwithin 2× of actual value",
        transform=ax2.transAxes,
        va="top",
        ha="left",
        fontsize=9.5,
        fontweight="semibold",
        color=CHARCOAL,
        bbox=dict(boxstyle="round,pad=0.45", facecolor="#F8FAF9", edgecolor=BORDER),
    )

    fig.suptitle(
        "Held-Out Evaluation: Yield-Offset RandomForest Generalization",
        fontsize=17,
        fontweight="bold",
        color=CHARCOAL,
        x=0.04,
        ha="left",
        y=0.96,
    )
    fig.text(
        0.04,
        0.90,
        "Evaluated on untouched 20% stratified test split (n = 839 across all 72 crops); achieves R² = 0.9769 without target leakage",
        fontsize=10.5,
        color=SLATE,
    )
    out = out_dir / "03_test_actual_vs_predicted.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def chart_04_feature_importance(imp_df: pd.DataFrame, out_dir: Path) -> Path:
    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(13.5, 6.0), gridspec_kw={"width_ratios": [1.0, 1.55]}
    )
    fig.subplots_adjust(wspace=0.32, top=0.80, bottom=0.14, left=0.12, right=0.96)

    # Left: Top 5 Overall Drivers (including Area)
    top5 = imp_df.head(5).iloc[::-1]
    cols5 = [DEEP_FOREST if f == "Area" else MINT for f in top5["feature"]]
    bars1 = ax1.barh(
        top5["feature"],
        top5["importance_mean"],
        xerr=top5["importance_std"],
        color=cols5,
        height=0.58,
        error_kw={"ecolor": CHARCOAL, "elinewidth": 1.1, "capsize": 3},
        zorder=3,
    )
    style_axes(ax1, "x")
    ax1.set_xlim(0, 20.5)
    ax1.set_xlabel("Test R² Drop on Permutation")
    ax1.set_title("Overall Drivers (Scale + Yield)", loc="left", pad=10)
    for bar, mean_v, std_v in zip(bars1, top5["importance_mean"], top5["importance_std"]):
        ax1.text(
            mean_v + std_v + 0.35,
            bar.get_y() + bar.get_height() / 2,
            f"{mean_v:.2f}",
            va="center",
            fontsize=9.5,
            fontweight="semibold",
            color=CHARCOAL,
        )

    # Right: Agronomic & Crop-Calendar Drivers (excluding Area)
    non_area = imp_df[imp_df["feature"] != "Area"].head(10).iloc[::-1]
    cols_na = [
        AZURE if ("Temp" in f or "Humidity" in f) else (HARVEST_GOLD if f in {"Crop Name", "Season", "Transplant", "Growth", "Harvest"} else EMERALD)
        for f in non_area["feature"]
    ]
    bars2 = ax2.barh(
        non_area["feature"],
        non_area["importance_mean"],
        xerr=non_area["importance_std"],
        color=cols_na,
        height=0.64,
        error_kw={"ecolor": CHARCOAL, "elinewidth": 1.0, "capsize": 2.5},
        zorder=3,
    )
    style_axes(ax2, "x")
    max_x = float((non_area["importance_mean"] + non_area["importance_std"]).max())
    ax2.set_xlim(0, max_x * 1.18)
    ax2.set_xlabel("Test R² Drop on Permutation (Zoomed View)")
    ax2.set_title("Top Agronomic, Climate & Crop Features (Excl. Area)", loc="left", pad=10)
    for bar, mean_v, std_v in zip(bars2, non_area["importance_mean"], non_area["importance_std"]):
        ax2.text(
            mean_v + std_v + max_x * 0.02,
            bar.get_y() + bar.get_height() / 2,
            f"{mean_v:.3f}",
            va="center",
            fontsize=9.0,
            fontweight="semibold",
            color=CHARCOAL,
        )

    # Small legend on ax2 for feature groups
    from matplotlib.patches import Patch

    legend_handles = [
        Patch(facecolor=AZURE, label="Climate (Temp / Humidity)"),
        Patch(facecolor=HARVEST_GOLD, label="Crop & Calendar"),
        Patch(facecolor=EMERALD, label="Scale (log1p Area)"),
    ]
    ax2.legend(handles=legend_handles, loc="lower right", frameon=True, facecolor=CANVAS, edgecolor=BORDER, fontsize=9)

    fig.suptitle(
        "What Drives Crop Production? Permutation Feature Importance",
        fontsize=17,
        fontweight="bold",
        color=CHARCOAL,
        x=0.04,
        ha="left",
        y=0.96,
    )
    fig.text(
        0.04,
        0.90,
        "Measured as mean R² decrease (±1 SD, 5 repeats) on held-out test set (n = 839); Area drives scale while climate & crop features govern yield rate",
        fontsize=10.5,
        color=SLATE,
    )
    out = out_dir / "04_feature_importance.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def chart_05_top_predictions(pred_df: pd.DataFrame, out_dir: Path) -> Path:
    top12 = pred_df.sort_values("Actual_Production", ascending=False).head(12).iloc[::-1].copy()
    labels = [f"{r['District']} — {r['Crop Name']}" for _, r in top12.iterrows()]
    actual_k = top12["Actual_Production"].to_numpy() / 1000.0
    pred_k = top12["Predicted_Production"].to_numpy() / 1000.0

    y = np.arange(len(labels))
    h = 0.36

    fig, ax = plt.subplots(figsize=(13.2, 6.4))
    fig.subplots_adjust(top=0.81, bottom=0.13, left=0.22, right=0.95)

    b1 = ax.barh(y + h / 2, actual_k, height=h, color=CHARCOAL, alpha=0.85, label="Actual Production", zorder=3)
    b2 = ax.barh(y - h / 2, pred_k, height=h, color=MINT, label="Predicted (Yield-Offset RF)", zorder=3)

    style_axes(ax, "x")
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=10, fontweight="semibold")
    ax.set_xlabel("Crop Production (Thousand Units / Tons)")
    ax.set_xlim(0, max(actual_k.max(), pred_k.max()) * 1.18)
    ax.xaxis.set_major_formatter(mtick.FuncFormatter(lambda x, _: f"{x:,.0f}k"))

    for i, (act, pred) in enumerate(zip(actual_k, pred_k)):
        x_end = max(act, pred)
        pct_err = abs(pred - act) / act * 100.0
        ax.text(
            x_end + 12,
            y[i],
            f"Act: {act:,.0f}k | Pred: {pred:,.0f}k ({pct_err:.1f}% err)",
            va="center",
            fontsize=8.8,
            color=SLATE,
        )

    ax.legend(loc="lower right", frameon=True, facecolor=CANVAS, edgecolor=BORDER, fontsize=10)
    fig.suptitle(
        "Held-Out Test Predictions: Top 12 District–Crop Records",
        fontsize=17,
        fontweight="bold",
        color=CHARCOAL,
        x=0.04,
        ha="left",
        y=0.96,
    )
    fig.text(
        0.04,
        0.90,
        "Comparison on largest unseen test records (Boro, Aman, Maize 2, Jute); model tracks regional production magnitudes without high-end collapse",
        fontsize=10.5,
        color=SLATE,
    )
    out = out_dir / "05_top_heldout_predictions.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def chart_06_compact_cv(cv_df: pd.DataFrame, out_dir: Path) -> Path:
    """Compact half-slide friendly CV R2 & RMSE comparison contrasting Baselines vs Yield-Offset RF."""
    keep = [
        "Ridge (Raw-Target)",
        "HistGradientBoosting (Log-Target)",
        "RandomForest (Raw-Target)",
        "Yield-Offset Ridge",
        "Ridge (Log-Target, log1p_Area)",
        "Yield-Offset HistGradientBoosting",
        "Yield-Offset ExtraTrees",
        "Yield-Offset RandomForest",
    ]
    df_plot = cv_df[cv_df["model"].isin(keep)].sort_values("cv_r2_mean", ascending=True).reset_index(drop=True)
    short_names = {
        "Ridge (Raw-Target)": "Baseline: Raw Ridge",
        "HistGradientBoosting (Log-Target)": "Baseline: HistGB (Log)",
        "RandomForest (Raw-Target)": "Baseline: Raw RF",
        "Yield-Offset Ridge": "Yield-Offset Ridge",
        "Ridge (Log-Target, log1p_Area)": "Ridge (Log + logArea)",
        "Yield-Offset HistGradientBoosting": "Yield-Offset HistGB",
        "Yield-Offset ExtraTrees": "Yield-Offset ExtraTrees",
        "Yield-Offset RandomForest": "Ours: Yield-Offset RF",
    }
    labels = [short_names[m] for m in df_plot["model"]]
    is_ours = df_plot["model"] == "Yield-Offset RandomForest"
    is_offset = df_plot["model"].str.startswith("Yield-Offset")

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(7.6, 5.4), sharey=True)
    fig.subplots_adjust(wspace=0.14, top=0.84, bottom=0.14, left=0.33, right=0.97)

    cols_r2 = [DEEP_FOREST if b else (MINT if o else MUTED) for b, o in zip(is_ours, is_offset)]
    bars1 = ax1.barh(labels, df_plot["cv_r2_mean"], color=cols_r2, height=0.62, zorder=3)
    style_axes(ax1, "x")
    ax1.set_xlim(0.82, 1.015)
    ax1.set_xlabel("5-Fold CV R² ↑", fontsize=10.5)
    ax1.set_title("Accuracy (R²)", loc="left", fontsize=12, pad=8)
    for idx, (bar, r2) in enumerate(zip(bars1, df_plot["cv_r2_mean"])):
        ax1.text(
            r2 + 0.004,
            bar.get_y() + bar.get_height() / 2,
            f"{r2:.4f}",
            va="center",
            fontsize=9.5,
            fontweight="bold" if is_ours.iloc[idx] else "normal",
            color=DEEP_FOREST if is_ours.iloc[idx] else CHARCOAL,
        )
    for tick, b in zip(ax1.get_yticklabels(), is_ours):
        tick.set_fontsize(10)
        if b:
            tick.set_fontweight("bold")
            tick.set_color(DEEP_FOREST)

    cols_rmse = [DEEP_FOREST if b else (AZURE if o else MUTED) for b, o in zip(is_ours, is_offset)]
    bars2 = ax2.barh(labels, df_plot["cv_rmse_mean"] / 1000.0, color=cols_rmse, height=0.62, zorder=3)
    style_axes(ax2, "x")
    ax2.set_xlim(0, 29.5)
    ax2.set_xlabel("5-Fold CV RMSE (k) ↓", fontsize=10.5)
    ax2.set_title("Error (RMSE)", loc="left", fontsize=12, pad=8)
    for idx, (bar, rmse_k) in enumerate(zip(bars2, df_plot["cv_rmse_mean"] / 1000.0)):
        ax2.text(
            rmse_k + 0.5,
            bar.get_y() + bar.get_height() / 2,
            f"{rmse_k:.1f}k",
            va="center",
            fontsize=9.5,
            fontweight="bold" if is_ours.iloc[idx] else "normal",
            color=DEEP_FOREST if is_ours.iloc[idx] else CHARCOAL,
        )

    fig.suptitle("5-Fold CV: Existing Baselines vs. Our Model", fontsize=13.5, fontweight="bold", color=CHARCOAL, x=0.04, ha="left", y=0.96)
    out = out_dir / "02_compact_cv_comparison.png"
    fig.savefig(out, dpi=300)
    plt.close(fig)
    return out


def main() -> None:
    apply_slide_style()
    root = Path(__file__).resolve().parent.parent
    artifacts = root / "artifacts"
    out_dir = artifacts / "charts"
    out_dir.mkdir(parents=True, exist_ok=True)

    df_clean = pd.read_csv(root / "data" / "SPAS-Dataset-BD-cleaned.csv")
    cv_df = pd.read_csv(artifacts / "cv_model_comparison.csv")
    pred_df = pd.read_csv(artifacts / "test_predictions.csv")
    imp_df = pd.read_csv(artifacts / "feature_importance.csv")
    summary = json.loads((artifacts / "evaluation_summary.json").read_text(encoding="utf-8"))

    paths = [
        chart_01_dataset_overview(df_clean, summary, out_dir),
        chart_02_model_comparison(cv_df, out_dir),
        chart_03_test_performance(pred_df, summary, out_dir),
        chart_04_feature_importance(imp_df, out_dir),
        chart_05_top_predictions(pred_df, out_dir),
        chart_06_compact_cv(cv_df, out_dir),
    ]
    for p in paths:
        print(f"Generated: {p}")


if __name__ == "__main__":
    main()
