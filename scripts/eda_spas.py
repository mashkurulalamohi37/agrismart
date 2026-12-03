"""Exploratory Data Analysis on extracted SPAS-Dataset-BD.csv."""

from __future__ import annotations

from pathlib import Path
import numpy as np
import pandas as pd


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    df = pd.read_csv(root / "data" / "SPAS-Dataset-BD.csv", keep_default_na=False)
    print(f"Loaded shape: {df.shape}")
    print("Columns:", list(df.columns))

    print("\n--- Head & Tail ---")
    print(df.head(3).to_string())
    print(df.tail(3).to_string())

    print("\n--- Missing / Excel error tokens per column ---")
    err_tokens = {"", "#DIV/0!", "#REF!", "#VALUE!", "#N/A", "NA", "N/A", "nan", "None"}
    for col in df.columns:
        vals = df[col].astype(str).str.strip()
        empty_cnt = int((vals == "").sum())
        err_cnt = int(vals.isin(err_tokens - {""}).sum())
        if empty_cnt or err_cnt:
            bad = vals[vals.isin(err_tokens)].value_counts().to_dict()
            print(f"  {col}: empty={empty_cnt}, err={err_cnt}, breakdown={bad}")

    # Convert numeric columns
    num_cols = [
        "Area",
        "AP Ratio",
        "Avg Temp",
        "Avg Humidity",
        "Production",
        "Max Temp",
        "Min Temp",
        "Max Relative Humidity",
        "Min Relative Humidity",
    ]
    df_num = df.copy()
    for c in num_cols:
        df_num[c] = pd.to_numeric(df_num[c], errors="coerce")
        n_bad = int(df_num[c].isna().sum())
        if n_bad:
            print(f"Numeric coercion NaNs in {c}: {n_bad}")

    print("\n--- Specific anomalous rows ---")
    bad_mask = (
        (df["AP Ratio"] == "#DIV/0!")
        | (df["Crop Name"] == "#REF!")
        | (df["Season"].str.strip() == "")
        | (df_num["Area"] == 0)
        | (df_num["Production"] == 0)
    )
    print(f"Total anomalous/zero rows: {int(bad_mask.sum())}")
    print(df.loc[bad_mask, ["Area", "AP Ratio", "District", "Season", "Crop Name", "Production"]].head(40).to_string())

    print("\n--- Cardinality ---")
    for c in ["District", "Season", "Crop Name", "Transplant", "Growth", "Harvest"]:
        print(f"  {c}: nunique={df[c].nunique()} -> sample={df[c].unique()[:10].tolist()}")

    # Check if climate/calendar features are constant per Crop Name (excluding #REF! row)
    clean_crop = df_num[df_num["Crop Name"] != "#REF!"].copy()
    crop_varying = {}
    for c in ["Season", "Avg Temp", "Avg Humidity", "Transplant", "Growth", "Harvest", "Max Temp", "Min Temp", "Max Relative Humidity", "Min Relative Humidity"]:
        grp = clean_crop.groupby("Crop Name")[c].nunique()
        varying = grp[grp > 1]
        crop_varying[c] = varying.to_dict()
    print("\n--- Features that vary WITHIN a Crop Name (across districts) ---")
    for c, d in crop_varying.items():
        print(f"  {c}: {len(d)} crops vary -> {d}")

    # Check whether climate vector uniquely determines Crop Name
    climate_cols = ["Avg Temp", "Avg Humidity", "Max Temp", "Min Temp", "Max Relative Humidity", "Min Relative Humidity", "Season", "Transplant", "Growth", "Harvest"]
    sig = clean_crop.groupby("Crop Name")[climate_cols].first()
    dup_sigs = sig.duplicated(keep=False)
    print(f"\nCrops with identical climate+calendar signature: {int(dup_sigs.sum())} / {len(sig)}")
    if dup_sigs.sum() > 0:
        print(sig[dup_sigs].sort_values(climate_cols).to_string())

    # Check numeric distributions
    print("\n--- Numeric Summary ---")
    print(df_num[num_cols].describe().T[["count", "mean", "std", "min", "50%", "max"]].to_string())

    # Verify AP Ratio vs Production / Area
    valid = df_num[(df_num["Area"] > 0) & df_num["AP Ratio"].notna()]
    ratio_diff = (valid["Production"] / valid["Area"] - valid["AP Ratio"]).abs()
    print(f"\nMax |Production/Area - AP Ratio| on Area>0 rows (n={len(valid)}): {ratio_diff.max():.6e}")

    # Verify RH swap
    rh_inverted = int((df_num["Max Relative Humidity"] < df_num["Min Relative Humidity"]).sum())
    print(f"Rows where 'Max Relative Humidity' < 'Min Relative Humidity': {rh_inverted} / {len(df_num)}")

    # Zero production / zero area stats
    print(f"Rows with Area == 0: {int((df_num['Area'] == 0).sum())}")
    print(f"Rows with Production == 0: {int((df_num['Production'] == 0).sum())}")
    print(f"Rows with Area > 0 and Production == 0: {int(((df_num['Area'] > 0) & (df_num['Production'] == 0)).sum())}")
    print(f"Rows with Area == 0 and Production > 0: {int(((df_num['Area'] == 0) & (df_num['Production'] > 0)).sum())}")


if __name__ == "__main__":
    main()
