"""Clean SPAS-Dataset-BD, benchmark candidate ML models via 5-fold CV, and evaluate the winner."""

from __future__ import annotations

import json
import re
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
from sklearn.base import BaseEstimator, RegressorMixin, clone
from sklearn.compose import ColumnTransformer, TransformedTargetRegressor
from sklearn.ensemble import (
    ExtraTreesRegressor,
    GradientBoostingRegressor,
    HistGradientBoostingRegressor,
    RandomForestRegressor,
)
from sklearn.inspection import permutation_importance
from sklearn.linear_model import HuberRegressor, Ridge
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score, root_mean_squared_error
from sklearn.model_selection import StratifiedKFold, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, OrdinalEncoder, StandardScaler


RANDOM_STATE = 42


class AreaScaledLogYieldRegressor(BaseEstimator, RegressorMixin):
    """Fit regression on log1p(Production / Area) and scale predictions back by Area.

    Uses log(Area) as an exact multiplicative exposure offset so models focus on
    Crop x District x Climate productivity rather than fitting a staircase to Area.
    """

    def __init__(self, estimator: BaseEstimator, area_col: str = "Area") -> None:
        self.estimator = estimator
        self.area_col = area_col

    def fit(self, X: pd.DataFrame, y: np.ndarray) -> "AreaScaledLogYieldRegressor":
        area = X[self.area_col].to_numpy(dtype=float)
        y_arr = np.asarray(y, dtype=float)
        log_yield = np.log1p(np.clip(y_arr / area, 0.0, None))
        self.estimator_ = clone(self.estimator)
        self.estimator_.fit(X, log_yield)
        return self

    def predict(self, X: pd.DataFrame) -> np.ndarray:
        area = X[self.area_col].to_numpy(dtype=float)
        pred_log_yield = self.estimator_.predict(X)
        pred_yield = np.clip(np.expm1(pred_log_yield), 0.0, None)
        return area * pred_yield


def load_and_clean_spas(csv_path: Path) -> tuple[pd.DataFrame, dict]:
    """Load extracted SPAS-Dataset-BD CSV and apply transparent domain cleaning."""
    raw = pd.read_csv(csv_path, keep_default_na=False)
    stats: dict[str, object] = {"raw_rows": int(len(raw)), "raw_cols": int(raw.shape[1])}
    df = raw.copy()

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
    for col in num_cols:
        df[col] = pd.to_numeric(df[col], errors="coerce")

    # Swap inverted relative humidity headers (verified across all 4,608 rows)
    rh_inverted = int((df["Max Relative Humidity"] < df["Min Relative Humidity"]).sum())
    if rh_inverted > 0:
        max_rh = df["Min Relative Humidity"].copy()
        min_rh = df["Max Relative Humidity"].copy()
        df["Max Relative Humidity"] = max_rh
        df["Min Relative Humidity"] = min_rh
    stats["rh_headers_swapped_rows"] = rh_inverted

    for col in ["District", "Season", "Crop Name", "Transplant", "Growth", "Harvest"]:
        df[col] = df[col].astype(str).apply(lambda s: re.sub(r"\s+", " ", s).strip())

    # Impute '#REF!' Crop Name using matching climate+calendar signature
    ref_mask = df["Crop Name"] == "#REF!"
    stats["crop_ref_imputed"] = int(ref_mask.sum())
    if ref_mask.any():
        sig_cols = ["Season", "Avg Temp", "Avg Humidity", "Max Temp", "Min Temp", "Growth", "Harvest"]
        known = df[~ref_mask]
        crop_by_sig = known.groupby(sig_cols)["Crop Name"].agg(lambda s: s.mode().iat[0])
        for idx in df.index[ref_mask]:
            key = tuple(df.loc[idx, sig_cols])
            df.loc[idx, "Crop Name"] = crop_by_sig.get(key, "Unknown")

    # Impute missing Season using crop-level mode
    missing_season = df["Season"] == ""
    stats["missing_season_imputed"] = int(missing_season.sum())
    if missing_season.any():
        season_by_crop = df[~missing_season].groupby("Crop Name")["Season"].agg(lambda s: s.mode().iat[0])
        for idx in df.index[missing_season]:
            df.loc[idx, "Season"] = season_by_crop.get(df.loc[idx, "Crop Name"], "Unknown")

    # Drop Area == 0 rows (where AP Ratio is '#DIV/0!')
    zero_area_mask = df["Area"] <= 0
    stats["zero_area_dropped"] = int(zero_area_mask.sum())
    df = df[~zero_area_mask].copy().reset_index(drop=True)
    stats["clean_rows"] = int(len(df))

    # Non-leaking engineered features (AP Ratio is NEVER used as a predictor)
    df["log1p_Area"] = np.log1p(df["Area"])
    df["Temp_Range"] = df["Max Temp"] - df["Min Temp"]
    df["Humidity_Range"] = df["Max Relative Humidity"] - df["Min Relative Humidity"]

    return df, stats


def build_candidate_models(
    num_features: list[str],
    log_num_features: list[str],
    cat_features: list[str],
) -> dict[str, BaseEstimator]:
    """Create candidate models comparing direct, log-target, and yield-offset formulations."""
    ohe_linear_log = ColumnTransformer(
        transformers=[
            ("num", StandardScaler(), log_num_features),
            ("cat", OneHotEncoder(handle_unknown="ignore"), cat_features),
        ]
    )
    ohe_dense = ColumnTransformer(
        transformers=[
            ("num", "passthrough", num_features),
            ("cat", OneHotEncoder(handle_unknown="ignore", sparse_output=False), cat_features),
        ]
    )
    ordinal_prep = ColumnTransformer(
        transformers=[
            ("num", "passthrough", num_features),
            (
                "cat",
                OrdinalEncoder(handle_unknown="use_encoded_value", unknown_value=-1),
                cat_features,
            ),
        ]
    )
    cat_indices = list(range(len(num_features), len(num_features) + len(cat_features)))

    def log_wrapped(estimator: Pipeline) -> TransformedTargetRegressor:
        return TransformedTargetRegressor(
            regressor=estimator,
            func=np.log1p,
            inverse_func=np.expm1,
            check_inverse=False,
        )

    models: dict[str, BaseEstimator] = {
        # Direct production baselines
        "Ridge (Raw-Target)": Pipeline(
            [
                (
                    "prep",
                    ColumnTransformer(
                        [
                            ("num", StandardScaler(), num_features),
                            ("cat", OneHotEncoder(handle_unknown="ignore"), cat_features),
                        ]
                    ),
                ),
                ("model", Ridge(alpha=1.0)),
            ]
        ),
        "Ridge (Log-Target, log1p_Area)": log_wrapped(
            Pipeline([("prep", ohe_linear_log), ("model", Ridge(alpha=1.0))])
        ),
        "RandomForest (Raw-Target)": Pipeline(
            [
                ("prep", ohe_dense),
                (
                    "model",
                    RandomForestRegressor(
                        n_estimators=200,
                        min_samples_leaf=2,
                        random_state=RANDOM_STATE,
                        n_jobs=-1,
                    ),
                ),
            ]
        ),
        "HistGradientBoosting (Log-Target)": log_wrapped(
            Pipeline(
                [
                    ("prep", ordinal_prep),
                    (
                        "model",
                        HistGradientBoostingRegressor(
                            max_iter=400,
                            learning_rate=0.05,
                            max_leaf_nodes=63,
                            min_samples_leaf=10,
                            l2_regularization=0.1,
                            categorical_features=cat_indices,
                            random_state=RANDOM_STATE,
                        ),
                    ),
                ]
            )
        ),
        # Exposure-offset Yield models: Production = Area * expm1(f(features))
        "Yield-Offset Ridge": AreaScaledLogYieldRegressor(
            Pipeline([("prep", ohe_linear_log), ("model", Ridge(alpha=2.0))])
        ),
        "Yield-Offset Huber": AreaScaledLogYieldRegressor(
            Pipeline([("prep", ohe_linear_log), ("model", HuberRegressor(max_iter=500, alpha=1.0))])
        ),
        "Yield-Offset RandomForest": AreaScaledLogYieldRegressor(
            Pipeline(
                [
                    ("prep", ohe_dense),
                    (
                        "model",
                        RandomForestRegressor(
                            n_estimators=250,
                            min_samples_leaf=2,
                            random_state=RANDOM_STATE,
                            n_jobs=-1,
                        ),
                    ),
                ]
            )
        ),
        "Yield-Offset ExtraTrees": AreaScaledLogYieldRegressor(
            Pipeline(
                [
                    ("prep", ohe_dense),
                    (
                        "model",
                        ExtraTreesRegressor(
                            n_estimators=250,
                            min_samples_leaf=2,
                            random_state=RANDOM_STATE,
                            n_jobs=-1,
                        ),
                    ),
                ]
            )
        ),
        "Yield-Offset GradientBoosting": AreaScaledLogYieldRegressor(
            Pipeline(
                [
                    ("prep", ohe_dense),
                    (
                        "model",
                        GradientBoostingRegressor(
                            n_estimators=300,
                            learning_rate=0.05,
                            max_depth=4,
                            subsample=0.85,
                            random_state=RANDOM_STATE,
                        ),
                    ),
                ]
            )
        ),
        "Yield-Offset HistGradientBoosting": AreaScaledLogYieldRegressor(
            Pipeline(
                [
                    ("prep", ordinal_prep),
                    (
                        "model",
                        HistGradientBoostingRegressor(
                            max_iter=400,
                            learning_rate=0.04,
                            max_leaf_nodes=31,
                            min_samples_leaf=15,
                            l2_regularization=1.0,
                            categorical_features=cat_indices,
                            random_state=RANDOM_STATE,
                        ),
                    ),
                ]
            )
        ),
    }
    return models


def compute_metrics(y_true: np.ndarray, y_pred: np.ndarray) -> dict[str, float]:
    y_pred_clipped = np.clip(y_pred, 0.0, None)
    return {
        "r2": float(r2_score(y_true, y_pred_clipped)),
        "rmse": float(root_mean_squared_error(y_true, y_pred_clipped)),
        "mae": float(mean_absolute_error(y_true, y_pred_clipped)),
        "rmsle": float(np.sqrt(mean_squared_error(np.log1p(y_true), np.log1p(y_pred_clipped)))),
    }


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    artifacts_dir = root / "artifacts"
    artifacts_dir.mkdir(parents=True, exist_ok=True)

    df, clean_stats = load_and_clean_spas(root / "data" / "SPAS-Dataset-BD.csv")
    df.to_csv(root / "data" / "SPAS-Dataset-BD-cleaned.csv", index=False, encoding="utf-8")
    print("=== Data Cleaning Summary ===")
    print(json.dumps(clean_stats, indent=2))

    num_features = [
        "Area",
        "log1p_Area",
        "Avg Temp",
        "Avg Humidity",
        "Max Temp",
        "Min Temp",
        "Max Relative Humidity",
        "Min Relative Humidity",
        "Temp_Range",
        "Humidity_Range",
    ]
    # Exclude raw linear Area inside linear log-space models to avoid exponential tail blowup
    log_num_features = [c for c in num_features if c != "Area"]
    cat_features = ["District", "Crop Name", "Season", "Transplant", "Growth", "Harvest"]
    feature_cols = num_features + cat_features

    X = df[feature_cols]
    y = df["Production"].to_numpy(dtype=float)

    X_train, X_test, y_train, y_test = train_test_split(
        X,
        y,
        test_size=0.20,
        random_state=RANDOM_STATE,
        stratify=df["Crop Name"],
    )
    print(f"\nTrain shape: {X_train.shape}, Test shape: {X_test.shape}")

    cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=RANDOM_STATE)
    cv_splits = list(cv.split(X_train, X_train["Crop Name"]))

    models = build_candidate_models(num_features, log_num_features, cat_features)
    cv_rows = []

    print("\n=== 5-Fold Stratified Cross-Validation (on 80% Train Set) ===")
    for name, model in models.items():
        fold_metrics = []
        for tr_idx, va_idx in cv_splits:
            X_tr, X_va = X_train.iloc[tr_idx], X_train.iloc[va_idx]
            y_tr, y_va = y_train[tr_idx], y_train[va_idx]
            m_clone = clone(model)
            m_clone.fit(X_tr, y_tr)
            preds = m_clone.predict(X_va)
            fold_metrics.append(compute_metrics(y_va, preds))

        agg = {
            "model": name,
            "cv_r2_mean": float(np.mean([m["r2"] for m in fold_metrics])),
            "cv_r2_std": float(np.std([m["r2"] for m in fold_metrics])),
            "cv_rmse_mean": float(np.mean([m["rmse"] for m in fold_metrics])),
            "cv_mae_mean": float(np.mean([m["mae"] for m in fold_metrics])),
            "cv_rmsle_mean": float(np.mean([m["rmsle"] for m in fold_metrics])),
        }
        cv_rows.append(agg)
        print(
            f"  {name:35s} | R2={agg['cv_r2_mean']:.4f} (+/-{agg['cv_r2_std']:.4f}) "
            f"| RMSE={agg['cv_rmse_mean']:9.2f} | MAE={agg['cv_mae_mean']:8.2f} | RMSLE={agg['cv_rmsle_mean']:.4f}"
        )

    cv_df = pd.DataFrame(cv_rows).sort_values(by=["cv_r2_mean", "cv_rmsle_mean"], ascending=[False, True])
    cv_df.to_csv(artifacts_dir / "cv_model_comparison.csv", index=False)

    best_name = str(cv_df.iloc[0]["model"])
    best_model = clone(models[best_name])
    best_model.fit(X_train, y_train)
    test_preds = np.clip(best_model.predict(X_test), 0.0, None)
    test_metrics = compute_metrics(y_test, test_preds)

    true_ap = df.loc[X_test.index, "AP Ratio"].to_numpy(dtype=float)
    pred_ap = test_preds / X_test["Area"].to_numpy(dtype=float)
    implied_yield_metrics = compute_metrics(true_ap, pred_ap)

    print(f"\n=== Selected Best Model: {best_name} ===")
    print(f"Held-out Test Production Metrics: {json.dumps(test_metrics, indent=2)}")
    print(f"Held-out Test Implied Yield (AP Ratio) Metrics: {json.dumps(implied_yield_metrics, indent=2)}")

    # Compute permutation importance on held-out test set (R2 scoring)
    perm = permutation_importance(
        best_model,
        X_test,
        y_test,
        scoring="r2",
        n_repeats=5,
        random_state=RANDOM_STATE,
    )
    imp_df = pd.DataFrame(
        {
            "feature": feature_cols,
            "importance_mean": perm.importances_mean,
            "importance_std": perm.importances_std,
        }
    ).sort_values("importance_mean", ascending=False)
    imp_df.to_csv(artifacts_dir / "feature_importance.csv", index=False)
    print("\n--- Permutation Feature Importance (Test R2 drop) ---")
    print(imp_df.head(10).to_string(index=False))

    pred_df = X_test[["District", "Crop Name", "Season", "Area"]].copy()
    pred_df["Actual_Production"] = y_test
    pred_df["Predicted_Production"] = np.round(test_preds, 2)
    pred_df["Abs_Error"] = np.round(np.abs(y_test - pred_df["Predicted_Production"]), 2)
    pred_df["Actual_AP_Ratio"] = np.round(true_ap, 4)
    pred_df["Predicted_AP_Ratio"] = np.round(pred_ap, 4)
    pred_df.to_csv(artifacts_dir / "test_predictions.csv", index=False)

    print("\n--- Sample Held-out Test Predictions (Top 12 by Actual Production) ---")
    print(pred_df.sort_values("Actual_Production", ascending=False).head(12).to_string(index=False))

    joblib.dump(best_model, artifacts_dir / "best_production_model.joblib")
    summary = {
        "cleaning_stats": clean_stats,
        "train_rows": int(len(X_train)),
        "test_rows": int(len(X_test)),
        "selected_model": best_name,
        "cv_results": cv_rows,
        "test_production_metrics": test_metrics,
        "test_implied_yield_metrics": implied_yield_metrics,
        "top_features": imp_df.head(10).to_dict(orient="records"),
    }
    (artifacts_dir / "evaluation_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
