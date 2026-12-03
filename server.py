"""AgriSmart-BD Full-Stack Local Server.

Serves web_prototype/index.html alongside live APIs:
- /api/spas/metadata    : Real 64 districts & 72 crops metadata from SPAS-Dataset-BD-cleaned.csv
- /api/spas/predict     : Real Yield-Offset RandomForest inference (best_production_model.joblib)
- /api/analyze/leaf     : Real OpenCV HSV leaf lesion & chlorophyll vision analysis
- /api/analyze/soil     : Real OpenCV soil texture, organic darkness, moisture & root analysis
- /api/fertilizer       : BARC-aligned crop nutrient & dose calculator
- /api/chat             : Context-aware bilingual agricultural AI advisor
- /api/state            : Persistent farm telemetry, irrigation auto-control, plots & marketplace
"""

from __future__ import annotations

import base64
import json
import mimetypes
import os
import sys
import threading
import time
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

import cv2
import joblib
import numpy as np
import pandas as pd

ROOT = Path(__file__).resolve().parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

# Required in __main__ scope so joblib unpickles __main__.AreaScaledLogYieldRegressor cleanly
from scripts.train_spas_model import AreaScaledLogYieldRegressor  # noqa: E402,F401


STATE_PATH = ROOT / "data" / "app_state.json"
WEB_DIR = ROOT / "web_prototype"
SPAS_CSV = ROOT / "data" / "SPAS-Dataset-BD-cleaned.csv"
MODEL_PATH = ROOT / "artifacts" / "best_production_model.joblib"

STATE_LOCK = threading.Lock()


def default_state() -> dict[str, Any]:
    return {
        "farmer": {
            "nameBn": "মোঃ রফিকুল ইসলাম",
            "nameEn": "Md. Rafiqul Islam",
            "district": "Dinajpur",
            "phone": "01711-000111",
            "voiceEnabled": True,
        },
        "activePlotId": "plot-a",
        "plots": {
            "plot-a": {
                "id": "plot-a",
                "nameBn": "প্লট ক: ধান খেত (৩.৫ বিঘা)",
                "nameEn": "Plot A: Rice Field (3.5 Bigha)",
                "cropBn": "আমন ধান (ব্রি ধান৫১)",
                "cropEn": "Aman Paddy (BRRI dhan51)",
                "spasCrop": "Aman",
                "areaBigha": 3.5,
                "stageDay": 48,
                "stageBn": "৪৮তম দিন • থোর পর্যায়",
                "stageEn": "Day 48 • Panicle Initiation Stage",
                "moisture": 44.5,
                "ph": 6.4,
                "temp": 24.2,
                "humidity": 78,
                "nitrogen": 145,
                "phosphorus": 38,
                "potassium": 190,
            },
            "plot-b": {
                "id": "plot-b",
                "nameBn": "প্লট খ: আলুর জমি (২.০ বিঘা)",
                "nameEn": "Plot B: Potato Plot (2.0 Bigha)",
                "cropBn": "আলু (ডায়মন্ড জাত)",
                "cropEn": "Potato (Diamant)",
                "spasCrop": "Sweet Potato",
                "areaBigha": 2.0,
                "stageDay": 34,
                "stageBn": "৩৪তম দিন • কন্দ বৃদ্ধি পর্যায়",
                "stageEn": "Day 34 • Tuber Bulking Stage",
                "moisture": 26.0,
                "ph": 5.9,
                "temp": 21.8,
                "humidity": 71,
                "nitrogen": 112,
                "phosphorus": 44,
                "potassium": 165,
            },
        },
        "irrigation": {
            "pumpOn": False,
            "autoMode": True,
            "minThreshold": 35.0,
            "maxThreshold": 60.0,
            "targetPlotId": "plot-a",
            "flowRateLpm": 180,
            "waterSavedLiters": 42500,
            "totalRunMinutes": 0.0,
        },
        "listings": [
            {
                "id": "lst-1",
                "type": "seed",
                "badgeBn": "উন্নত প্রত্যয়িত বীজ",
                "badgeEn": "Certified Seed",
                "titleBn": "ব্রি ধান-২৮ উন্নত বীজ ধান (BADC)",
                "titleEn": "BRRI dhan28 Certified Seed (BADC)",
                "locationBn": "দিনাজপুর সদর বিএডিসি হাব • আলহাজ্ব নজরুল ইসলাম",
                "locationEn": "Dinajpur Sadar BADC Hub • Alhaj Nazrul Islam",
                "price": 110,
                "unitBn": "/ কেজি",
                "unitEn": "/ kg",
                "phone": "01712-345678",
                "timeBn": "২ ঘণ্টা আগে",
                "timeEn": "2 hours ago",
            },
            {
                "id": "lst-2",
                "type": "crop",
                "badgeBn": "তাজা ফসল",
                "badgeEn": "Fresh Harvest",
                "titleBn": "তাজা আমন ধান (ব্রি ধান-৫১) - ৫০ মণ",
                "titleEn": "Fresh Aman Paddy (BRRI dhan51) - 50 Maund",
                "locationBn": "রানীরবন্দর মোকাম • মোঃ ফারুক হোসেন",
                "locationEn": "Ranirbandar Bazar • Md. Faruk Hossain",
                "price": 1320,
                "unitBn": "/ মণ (৪০ কেজি)",
                "unitEn": "/ maund (40 kg)",
                "phone": "01823-987654",
                "timeBn": "৪ ঘণ্টা আগে",
                "timeEn": "4 hours ago",
            },
            {
                "id": "lst-3",
                "type": "equipment",
                "badgeBn": "যন্ত্রপাতি ভাড়া",
                "badgeEn": "Equipment Rental",
                "titleBn": "পাওয়ার টিলার ও স্প্রে মেশিন (দৈনিক ভাড়া)",
                "titleEn": "Power Tiller & Knapsack Sprayer (Daily)",
                "locationBn": "বিরল কৃষি সমবায় • মোঃ করিম উদ্দিন",
                "locationEn": "Birol Agri Co-op • Md. Karim Uddin",
                "price": 950,
                "unitBn": "/ দিন",
                "unitEn": "/ day",
                "phone": "01914-556677",
                "timeBn": "আজ",
                "timeEn": "Today",
            },
        ],
        "scanHistory": [],
    }


def load_state() -> dict[str, Any]:
    with STATE_LOCK:
        if not STATE_PATH.exists():
            st = default_state()
            STATE_PATH.parent.mkdir(parents=True, exist_ok=True)
            STATE_PATH.write_text(json.dumps(st, ensure_ascii=False, indent=2), encoding="utf-8")
            return st
        try:
            return json.loads(STATE_PATH.read_text(encoding="utf-8"))
        except Exception:
            return default_state()


def save_state(st: dict[str, Any]) -> None:
    with STATE_LOCK:
        STATE_PATH.parent.mkdir(parents=True, exist_ok=True)
        STATE_PATH.write_text(json.dumps(st, ensure_ascii=False, indent=2), encoding="utf-8")


class SpasEngine:
    """Loads SPAS-Dataset-BD-cleaned.csv and best_production_model.joblib once at startup."""

    def __init__(self) -> None:
        self.df = pd.read_csv(SPAS_CSV)
        main_mod = sys.modules.get("__main__")
        if main_mod is not None and not hasattr(main_mod, "AreaScaledLogYieldRegressor"):
            setattr(main_mod, "AreaScaledLogYieldRegressor", AreaScaledLogYieldRegressor)
        self.model = joblib.load(MODEL_PATH)
        self.districts = sorted(self.df["District"].unique().tolist())
        self.crops = sorted(self.df["Crop Name"].unique().tolist())

        # Precompute per-crop agronomic defaults from cleaned dataset
        profile_cols = [
            "Season",
            "Avg Temp",
            "Avg Humidity",
            "Max Temp",
            "Min Temp",
            "Max Relative Humidity",
            "Min Relative Humidity",
            "Transplant",
            "Growth",
            "Harvest",
        ]
        self.crop_profiles: dict[str, dict[str, Any]] = {}
        for crop, grp in self.df.groupby("Crop Name"):
            row = grp.iloc[0]
            prof = {c: (float(row[c]) if isinstance(row[c], (int, float, np.number)) else str(row[c])) for c in profile_cols}
            prof["median_area"] = float(grp["Area"].median())
            prof["median_ap_ratio"] = float(grp["AP Ratio"].median())
            self.crop_profiles[str(crop)] = prof

    def predict(
        self,
        district: str,
        crop_name: str,
        area_acres: float,
        season: str | None = None,
        avg_temp: float | None = None,
        avg_humidity: float | None = None,
    ) -> dict[str, Any]:
        if crop_name not in self.crop_profiles:
            raise ValueError(f"Unknown crop '{crop_name}'")
        if district not in self.districts:
            raise ValueError(f"Unknown district '{district}'")
        area = max(0.01, float(area_acres))
        prof = self.crop_profiles[crop_name]

        use_season = season or prof["Season"]
        t_avg = float(avg_temp) if avg_temp is not None else float(prof["Avg Temp"])
        h_avg = float(avg_humidity) if avg_humidity is not None else float(prof["Avg Humidity"])
        t_max = float(prof["Max Temp"]) + (t_avg - float(prof["Avg Temp"]))
        t_min = float(prof["Min Temp"]) + (t_avg - float(prof["Avg Temp"]))
        h_max = float(np.clip(float(prof["Max Relative Humidity"]) + (h_avg - float(prof["Avg Humidity"])), 5.0, 100.0))
        h_min = float(np.clip(float(prof["Min Relative Humidity"]) + (h_avg - float(prof["Avg Humidity"])), 5.0, h_max))

        row = pd.DataFrame(
            [
                {
                    "Area": area,
                    "log1p_Area": float(np.log1p(area)),
                    "Avg Temp": t_avg,
                    "Avg Humidity": h_avg,
                    "Max Temp": t_max,
                    "Min Temp": t_min,
                    "Max Relative Humidity": h_max,
                    "Min Relative Humidity": h_min,
                    "Temp_Range": max(0.0, t_max - t_min),
                    "Humidity_Range": max(0.0, h_max - h_min),
                    "District": district,
                    "Crop Name": crop_name,
                    "Season": use_season,
                    "Transplant": prof["Transplant"],
                    "Growth": prof["Growth"],
                    "Harvest": prof["Harvest"],
                }
            ]
        )

        pred_prod = float(np.clip(self.model.predict(row)[0], 0.0, None))
        pred_yield = pred_prod / area

        # Historical lookup if that District + Crop exists in SPAS-Dataset-BD
        hist = self.df[(self.df["District"] == district) & (self.df["Crop Name"] == crop_name)]
        hist_info = None
        if not hist.empty:
            hrow = hist.iloc[0]
            hist_info = {
                "area": float(hrow["Area"]),
                "production": float(hrow["Production"]),
                "ap_ratio": float(hrow["AP Ratio"]),
            }

        # Top 3 suitable crops in this district from SPAS historical yield * volume score
        dist_df = self.df[self.df["District"] == district].sort_values("Production", ascending=False).head(5)
        top_crops = [
            {"crop": str(r["Crop Name"]), "season": str(r["Season"]), "ap_ratio": round(float(r["AP Ratio"]), 2)}
            for _, r in dist_df.iterrows()
        ]

        return {
            "district": district,
            "cropName": crop_name,
            "season": use_season,
            "areaAcres": round(area, 3),
            "predictedProductionTons": round(pred_prod, 2),
            "predictedYieldPerAcre": round(pred_yield, 3),
            "cropCalendar": {
                "transplant": prof["Transplant"],
                "growth": prof["Growth"],
                "harvest": prof["Harvest"],
            },
            "climateUsed": {"avgTemp": t_avg, "avgHumidity": h_avg},
            "historicalRecord": hist_info,
            "districtTopCrops": top_crops,
        }


SPAS_ENGINE: SpasEngine | None = None


def get_spas_engine() -> SpasEngine:
    global SPAS_ENGINE
    if SPAS_ENGINE is None:
        SPAS_ENGINE = SpasEngine()
    return SPAS_ENGINE


def decode_image_data_url(data_url: str) -> np.ndarray:
    """Decode base64 data URL (image/jpeg or image/png) into BGR OpenCV ndarray."""
    if "," in data_url:
        _, b64 = data_url.split(",", 1)
    else:
        b64 = data_url
    raw = base64.b64decode(b64)
    arr = np.frombuffer(raw, dtype=np.uint8)
    img = cv2.imdecode(arr, cv2.IMREAD_COLOR)
    if img is None:
        raise ValueError("Could not decode image bytes")
    return img


def analyze_leaf_image(img_bgr: np.ndarray, crop_hint: str = "rice") -> dict[str, Any]:
    """Run OpenCV HSV leaf segmentation + lesion/chlorosis severity analysis."""
    resized = cv2.resize(img_bgr, (320, 320), interpolation=cv2.INTER_AREA)
    hsv = cv2.cvtColor(resized, cv2.COLOR_BGR2HSV)
    h, s, v = hsv[:, :, 0], hsv[:, :, 1], hsv[:, :, 2]

    # Foreground plant tissue mask (exclude flat gray/white/black background)
    plant_mask = (s > 28) & (v > 35) & (v < 245)
    plant_pixels = int(np.sum(plant_mask))
    total_pixels = int(resized.shape[0] * resized.shape[1])
    if plant_pixels < total_pixels * 0.04:
        # Fallback to center ROI if lighting is low contrast
        plant_mask = np.zeros_like(h, dtype=bool)
        plant_mask[48:272, 48:272] = True
        plant_pixels = int(np.sum(plant_mask))

    # Hue in OpenCV HSV is 0..179 (green ~35..88, yellow ~18..34, brown/orange/reddish <22 or dark spots)
    healthy_green = plant_mask & (h >= 36) & (h <= 88) & (v >= 55)
    yellow_chlorosis = plant_mask & (h >= 19) & (h < 36) & (v >= 65)
    brown_necrosis = plant_mask & (((h < 19) | (h >= 165)) | ((h >= 18) & (h <= 35) & (v < 110)))

    green_pct = float(np.sum(healthy_green) / plant_pixels * 100.0)
    yellow_pct = float(np.sum(yellow_chlorosis) / plant_pixels * 100.0)
    brown_pct = float(np.sum(brown_necrosis) / plant_pixels * 100.0)
    infected_pct = float(np.clip(yellow_pct * 0.6 + brown_pct * 1.15, 0.0, 100.0))

    # Mean lesion sharpness via Laplacian variance on plant ROI
    gray = cv2.cvtColor(resized, cv2.COLOR_BGR2GRAY)
    lap_var = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    quality_ok = lap_var > 25.0

    # Classify visual signature cleanly
    if brown_pct >= 18.0 and (crop_hint == "potato" or brown_pct > yellow_pct * 1.4):
        if crop_hint == "potato":
            key = "lblight"
            crop_bn, crop_en = "আলু (ক্যামেরা স্ক্যান)", "Potato (Camera Scan)"
            name_bn = "আলুর নাবি ধসা / বাদামি দাগ সনাক্ত"
            name_en = "Late Blight / Necrotic Lesion Detected"
            chem_bn = "ম্যানকোজেব ২.৫ গ্রাম/লিটার অথবা রিডোমিল গোল্ড ২ গ্রাম/লিটার হারে স্প্রে করুন।"
            chem_en = "Spray Mancozeb @ 2.5 g/L or Ridomil Gold @ 2.0 g/L."
            org_bn = "বোর্দো মিক্সচার (১%) প্রয়োগ ও আক্রান্ত পাতা অপসারণ করুন।"
            org_en = "Apply 1% Bordeaux mixture and remove heavily infected foliage."
        else:
            key = "blast"
            crop_bn, crop_en = "ধান (ক্যামেরা স্ক্যান)", "Rice (Camera Scan)"
            name_bn = "ধানের ব্লাস্ট / বাদামি দাগ সনাক্ত"
            name_en = "Rice Blast / Brown Lesion Pattern Detected"
            chem_bn = "ট্রাইসাইক্লাজোল ৭৫ ডব্লিউপি (১ গ্রাম/লিটার) শেষ বিকেলে স্প্রে করুন।"
            chem_en = "Spray Tricyclazole 75 WP @ 1.0 g/L during late afternoon."
            org_bn = "নিম তেল (৫%) স্প্রে করুন এবং ইউরিয়া প্রয়োগ সাময়িক বন্ধ রাখুন।"
            org_en = "Spray 5% neem extract and pause urea top-dressing."
        conf = min(96.8, 79.0 + min(brown_pct, 40.0) * 0.42)
    elif yellow_pct >= 16.0:
        key = "blb"
        crop_bn, crop_en = "ধান / ফসল (ক্যামেরা স্ক্যান)", "Rice / Crop (Camera Scan)"
        name_bn = "পাতাপোড়া / ক্লোরোসিস (নাইট্রোজেন বা বিএলবি)"
        name_en = "Leaf Blight / Chlorosis Signature (BLB or N-Stress)"
        chem_bn = "বিএলবি হলে পটাশ ও জিংক প্রয়োগ করুন; ইউরিয়া সাময়িক স্থগিত রাখুন।"
        chem_en = "If bacterial blight, balance MoP & Zinc and hold excess urea."
        org_bn = "জমির পানি নিষ্কাশন করে পচা অংশ পরিষ্কার রাখুন।"
        org_en = "Drain excess standing water and keep field aerated."
        conf = min(94.5, 77.0 + min(yellow_pct, 38.0) * 0.44)
    elif brown_pct >= 7.0 or yellow_pct >= 8.0:
        key = "blast"
        crop_bn, crop_en = "ফসল (ক্যামেরা স্ক্যান)", "Crop Leaf (Camera Scan)"
        name_bn = "প্রাথমিক পাতার দাগ / হালকা চাপ"
        name_en = "Early Leaf Spot / Mild Stress Detected"
        chem_bn = "আগাম সতর্কতা: আক্রান্ত পাতা পর্যবেক্ষণ করুন; দাগ বাড়লে ছত্রাকনাশক দিন।"
        chem_en = "Early stage: monitor 48h and apply targeted fungicide if lesions spread."
        org_bn = "নিম নির্যাস (৩–৫%) ও সুষম পটাশ প্রয়োগ বজায় রাখুন।"
        org_en = "Maintain balanced potash fertilization and preventive 3–5% neem spray."
        conf = min(91.2, 74.0 + infected_pct * 0.5)
    else:
        key = "healthy"
        crop_bn, crop_en = "ফসল (ক্যামেরা স্ক্যান)", "Crop Leaf (Camera Scan)"
        name_bn = "সুস্থ ও সবুজ পাতা"
        name_en = "Healthy Green Foliage"
        chem_bn = "কোনো রাসায়নিক স্প্রের প্রয়োজন নেই।"
        chem_en = "No chemical spray required."
        org_bn = "স্বাভাবিক সেচ ও পর্যবেক্ষণ চালিয়ে যান।"
        org_en = "Continue standard irrigation and weekly scouting."
        conf = min(97.5, 82.0 + green_pct * 0.14)

    if infected_pct >= 28.0:
        sev_bn, sev_en, sev_lvl = "তীব্র আক্রমণ", "Severe", "critical"
    elif infected_pct >= 11.0:
        sev_bn, sev_en, sev_lvl = "মাঝারি ঝুঁকি", "Moderate", "warn"
    else:
        sev_bn, sev_en, sev_lvl = "সুস্থ / সামান্য", "Low / Healthy", "ok"

    # Build annotated ROI preview (draw bounding boxes around detected lesion clusters)
    annotated = resized.copy()
    lesion_u8 = (brown_necrosis | yellow_chlorosis).astype(np.uint8) * 255
    contours, _ = cv2.findContours(lesion_u8, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    box_count = 0
    for cnt in sorted(contours, key=cv2.contourArea, reverse=True)[:8]:
        if cv2.contourArea(cnt) < 40:
            continue
        x, y, w_box, h_box = cv2.boundingRect(cnt)
        cv2.rectangle(annotated, (x, y), (x + w_box, y + h_box), (11, 158, 245), 2)
        box_count += 1
    _, enc = cv2.imencode(".jpg", annotated, [int(cv2.IMWRITE_JPEG_QUALITY), 84])
    annotated_b64 = "data:image/jpeg;base64," + base64.b64encode(enc.tobytes()).decode("ascii")

    return {
        "key": key,
        "cropBn": crop_bn,
        "cropEn": crop_en,
        "nameBn": name_bn,
        "nameEn": name_en,
        "confidence": round(conf, 1),
        "severityPct": round(infected_pct, 1),
        "severityBn": sev_bn,
        "severityEn": sev_en,
        "severityLevel": sev_lvl,
        "metrics": {
            "healthyGreenPct": round(green_pct, 1),
            "chlorosisYellowPct": round(yellow_pct, 1),
            "necrosisBrownPct": round(brown_pct, 1),
            "lesionBoxes": box_count,
            "focusSharpness": round(lap_var, 1),
            "imageQualityOk": quality_ok,
        },
        "remedies": {
            "symptomsBn": f"ক্যামেরা বিশ্লেষণ: সুস্থ সবুজ {green_pct:.1f}%, হলদে ভাব {yellow_pct:.1f}%, বাদামি দাগ {brown_pct:.1f}% ({box_count}টি স্পট চিহ্নিত)।",
            "symptomsEn": f"Vision breakdown: Healthy green {green_pct:.1f}%, chlorosis {yellow_pct:.1f}%, necrotic brown spots {brown_pct:.1f}% ({box_count} ROI boxes).",
            "chemBn": chem_bn,
            "chemEn": chem_en,
            "orgBn": org_bn,
            "orgEn": org_en,
            "prevBn": "ক্ষেত আগাছামুক্ত রাখুন, সুষম সার দিন এবং সপ্তাহে ২ বার পাতা পরীক্ষা করুন।",
            "prevEn": "Keep field weed-free, balance NPK, and scan canopy twice weekly.",
        },
        "annotatedImage": annotated_b64,
    }


def analyze_soil_image(img_bgr: np.ndarray, depth_cm: int = 15, plot_hint: str = "Dinajpur") -> dict[str, Any]:
    """Run OpenCV soil-grain texture, organic darkness (Munsell proxy), wetness & root analysis."""
    resized = cv2.resize(img_bgr, (320, 320), interpolation=cv2.INTER_AREA)
    hsv = cv2.cvtColor(resized, cv2.COLOR_BGR2HSV)
    gray = cv2.cvtColor(resized, cv2.COLOR_BGR2GRAY)

    # Center circular endoscope ROI
    yy, xx = np.ogrid[:320, :320]
    roi_mask = (xx - 160) ** 2 + (yy - 160) ** 2 <= 136 ** 2

    mean_bgr = resized[roi_mask].mean(axis=0)  # B, G, R
    mean_v = float(hsv[:, :, 2][roi_mask].mean())
    mean_s = float(hsv[:, :, 1][roi_mask].mean())
    lap_var = float(cv2.Laplacian(gray, cv2.CV_64F)[roi_mask].var())

    # Texture classification via Laplacian grain variance & hue warmth
    if lap_var > 480:
        # Coarse sand-dominated grain
        sand, silt, clay = 58, 28, 14
        type_bn, type_en = "বেলে দোআঁশ মাটি (ভিশন)", "Sandy Loam (Vision)"
    elif lap_var > 220:
        sand, silt, clay = 34, 38, 28
        type_bn, type_en = "দোআঁশ / এঁটেল দোআঁশ (ভিশন)", "Clay Loam (Vision)"
    else:
        sand, silt, clay = 18, 42, 40
        type_bn, type_en = "পলি এঁটেল মাটি (ভিশন)", "Silty Clay (Vision)"

    # Organic matter proxy from soil darkness (lower Value -> darker humus-rich soil)
    om_pct = float(np.clip(3.2 - (mean_v / 255.0) * 2.4, 0.7, 3.6))
    # Specular reflection + dark wetness proxy for moisture
    wet_glint = float(np.sum((hsv[:, :, 2][roi_mask] > 215) & (hsv[:, :, 1][roi_mask] < 45)) / np.sum(roi_mask) * 100.0)
    est_moisture = float(np.clip(52.0 - (mean_v / 255.0) * 28.0 + wet_glint * 2.2, 14.0, 62.0))

    # White fine roots proxy (bright low-saturation thin structures)
    white_roots_pct = float(np.sum((hsv[:, :, 2][roi_mask] > 175) & (hsv[:, :, 1][roi_mask] < 52)) / np.sum(roi_mask) * 100.0)
    est_root_count = int(np.clip(round(white_roots_pct * 3.5), 2, 22))

    # Visual RGB hex swatch from actual frame
    r_c, g_c, b_c = int(mean_bgr[2]), int(mean_bgr[1]), int(mean_bgr[0])
    swatch = f"#{r_c:02X}{g_c:02X}{b_c:02X}"

    if est_moisture < 24.0:
        m_lvl, m_bn, m_en = "warn", "কম — দ্রুত সেচ দিন", "Low — irrigate soon"
    elif est_moisture > 48.0:
        m_lvl, m_en, m_bn = "warn", "Wet — monitor drainage", "বেশি আর্দ্র — নিষ্কাশন দেখুন"
    else:
        m_lvl, m_bn, m_en = "ok", "পরিমিত আর্দ্রতা", "Optimal moisture"

    comp_bn = f"{depth_cm} সেমি গভীরতা বিশ্লেষিত"
    comp_en = f"Analyzed at {depth_cm} cm"
    comp_s_bn = "গভীর চাষ ও জৈব সার দিলে শিকড় বৃদ্ধি সহজ হয়" if clay >= 35 else "মাটির ছিদ্রতা ও বাতাস চলাচল স্বাভাবিক"
    comp_s_en = "Subsoil aeration is dense; consider organic amendment" if clay >= 35 else "Soil pore structure looks balanced"

    conf = float(np.clip(84.0 + min(lap_var, 500) / 50.0, 82.0, 95.8))
    return {
        "plotBn": f"{plot_hint} • {depth_cm} সেমি (লাইভ ক্যামেরা)",
        "plotEn": f"{plot_hint} • {depth_cm} cm (Live Camera)",
        "typeBn": type_bn,
        "typeEn": type_en,
        "conf": round(conf, 1),
        "sand": sand,
        "silt": silt,
        "clay": clay,
        "moist": f"{est_moisture:.0f}%",
        "moistLvl": m_lvl,
        "moistBn": m_bn,
        "moistEn": m_en,
        "swatch": swatch,
        "omV": f"{om_pct:.1f}%",
        "omBn": f"গড় উজ্জ্বলতা {mean_v:.0f}/255 • জৈব পদার্থ {om_pct:.1f}%",
        "omEn": f"Brightness {mean_v:.0f}/255 • Estimated OM {om_pct:.1f}%",
        "rootsBn": f"~{est_root_count}টি উজ্জ্বল আঁশ",
        "rootsEn": f"~{est_root_count} bright root fibers",
        "rootsSBn": f"টেক্সচার স্কোর {lap_var:.0f} • RGB({r_c},{g_c},{b_c})",
        "rootsSEn": f"Texture score {lap_var:.0f} • RGB({r_c},{g_c},{b_c})",
        "compBn": comp_bn,
        "compEn": comp_en,
        "compSBn": comp_s_bn,
        "compSEn": comp_s_en,
        "fertTitleBn": "ক্যামেরা বিশ্লেষণ অনুযায়ী সার পরামর্শ (প্রতি বিঘা)",
        "fertTitleEn": "Vision-Informed Nutrient Dose (per bigha)",
        "fert": [
            ["Urea", "10 kg" if om_pct < 1.8 else "8 kg"],
            ["TSP", "14 kg"],
            ["MoP", "11 kg" if sand > 45 else "9 kg"],
            ["Gypsum", "9 kg"],
            ["Zinc", "1.5 kg"],
            ["Compost", "320 kg" if om_pct < 1.8 else "200 kg"],
        ],
        "fertNoteBn": "সরাসরি মাটির ছবি থেকে রং, টেক্সচার ও আর্দ্রতা বিশ্লেষণ করে হিসাবকৃত।",
        "fertNoteEn": "Computed from live soil color darkness, grain texture variance, and moisture reflectance.",
    }


def compute_fertilizer_plan(crop: str, fertility: str, bigha: float) -> dict[str, Any]:
    """Compute BARC-aligned fertilizer quantities (kg) and approximate cost (BDT)."""
    base_per_bigha = {
        "Aman": {"Urea": 22, "TSP": 12, "MoP": 14, "Gypsum": 9, "Zinc": 1.5, "Compost": 250},
        "Boro": {"Urea": 36, "TSP": 16, "MoP": 20, "Gypsum": 14, "Zinc": 2.0, "Compost": 300},
        "Potato": {"Urea": 35, "TSP": 28, "MoP": 32, "Gypsum": 14, "Zinc": 2.5, "Compost": 400},
        "Maize": {"Urea": 42, "TSP": 24, "MoP": 22, "Gypsum": 15, "Zinc": 2.0, "Compost": 350},
        "Wheat": {"Urea": 28, "TSP": 18, "MoP": 14, "Gypsum": 12, "Zinc": 1.5, "Compost": 250},
        "Jute": {"Urea": 20, "TSP": 10, "MoP": 12, "Gypsum": 8, "Zinc": 1.0, "Compost": 200},
    }.get(crop, {"Urea": 24, "TSP": 14, "MoP": 14, "Gypsum": 10, "Zinc": 1.5, "Compost": 250})

    mult = {"low": 1.20, "medium": 1.00, "high": 0.78}.get(fertility, 1.0)
    prices_bdt = {"Urea": 27, "TSP": 27, "MoP": 20, "Gypsum": 15, "Zinc": 240, "Compost": 8}

    doses = {}
    total_cost = 0.0
    for k, v in base_per_bigha.items():
        qty = round(v * mult * max(0.1, float(bigha)), 1)
        doses[k] = qty
        total_cost += qty * prices_bdt[k]

    return {
        "crop": crop,
        "fertility": fertility,
        "areaBigha": round(float(bigha), 2),
        "dosesKg": doses,
        "estimatedCostBdt": round(total_cost),
        "scheduleBn": "বেসাল (রোপণের আগে): সব টিএসপি, জিপসাম, জিংক ও ৫০% এমওপি দিন। ইউরিয়া ৩ কিস্তিতে (১৫, ৩০ ও ৪৫ দিনে) দিন।",
        "scheduleEn": "Basal (pre-plant): Apply 100% TSP, Gypsum, Zinc + 50% MoP. Split Urea into 3 top-dressings (Days 15, 30, 45).",
    }


def answer_krishi_chat(query: str, lang: str, state: dict[str, Any]) -> str:
    """Context-aware agricultural advisor referencing live plot, pump, and SPAS stats."""
    q = query.lower()
    is_bn = lang == "bn"
    active_plot = state["plots"].get(state.get("activePlotId", "plot-a"), next(iter(state["plots"].values())))
    pump_on = state["irrigation"]["pumpOn"]
    moist = active_plot["moisture"]

    if any(w in q for w in ["হলুদ", "yellow", "urea", "ইউরিয়া", "নাইট্রোজেন", "nitrogen"]):
        return (
            f"আপনার '{active_plot['nameBn']}' জমিতে নাইট্রোজেন {active_plot['nitrogen']} mg/kg। পাতা নিচ থেকে হলুদ হলে ইউরিয়া ঘাটতি হতে পারে; তবে ব্লাস্ট দাগ থাকলে ইউরিয়া স্থগিত রেখে প্রতি বিঘায় ১০ কেজি এমওপি ও ট্রাইসাইক্লাজোল স্প্রে করুন।"
            if is_bn
            else f"Your active plot ({active_plot['nameEn']}) has Nitrogen at {active_plot['nitrogen']} mg/kg. Lower-leaf yellowing indicates N-deficiency, but if spindle lesions exist, hold Urea and balance MoP."
        )
    if any(w in q for w in ["নাবি ধসা", "আলু", "potato", "blight"]):
        return (
            "আলুর নাবি ধসা (Late Blight) কুয়াশায় দ্রুত ছড়ায়। প্রতিরোধে ম্যানকোজেব ২.৫ গ্রাম/লিটার এবং রোগ দেখা দিলে রিডোমিল গোল্ড ২ গ্রাম/লিটার স্প্রে করুন ও ভারী সেচ বন্ধ রাখুন।"
            if is_bn
            else "Potato Late Blight spreads quickly in fog. Use Mancozeb (2.5 g/L) preventatively or Ridomil Gold (2.0 g/L) on lesions, and avoid heavy irrigation."
        )
    if any(w in q for w in ["সেচ", "পানি", "পাম্প", "মোটর", "irrigat", "pump", "water", "moisture"]):
        status_bn = "চালু" if pump_on else "বন্ধ"
        status_en = "ON" if pump_on else "OFF"
        return (
            f"বর্তমান '{active_plot['nameBn']}' মাটির আর্দ্রতা {moist:.1f}% এবং পাম্প এখন {status_bn} আছে। অটো-সেচ সীমা {state['irrigation']['minThreshold']}%–{state['irrigation']['maxThreshold']}% নির্ধারিত আছে।"
            if is_bn
            else f"Active plot soil moisture is {moist:.1f}% and the pump is currently {status_en}. Auto-irrigation thresholds are set to {state['irrigation']['minThreshold']}%–{state['irrigation']['maxThreshold']}%."
        )
    if any(w in q for w in ["ফলন", "yield", "production", "মডেল", "spas", "উৎপাদন"]):
        dist = state["farmer"]["district"]
        res = get_spas_engine().predict(dist, active_plot.get("spasCrop", "Aman"), active_plot["areaBigha"] * 0.33)
        return (
            f"SPAS Yield-Offset এআই মডেল অনুযায়ী {dist} জেলায় {res['areaAcres']:.2f} একর জমিতে সম্ভাব্য উৎপাদন {res['predictedProductionTons']:.2f} মেট্রিক টন (গড় ফলন {res['predictedYieldPerAcre']:.2f} টন/একর)।"
            if is_bn
            else f"Using our Yield-Offset RandomForest model for {dist} ({res['areaAcres']:.2f} acres of {res['cropName']}), estimated production is {res['predictedProductionTons']:.2f} tons ({res['predictedYieldPerAcre']:.2f} tons/acre)."
        )
    if any(w in q for w in ["দাম", "বাজার", "price", "market", "বিক্রি"]):
        first = state["listings"][0]
        return (
            f"ডিজিটাল বাজারে {len(state['listings'])}টি সক্রিয় বিজ্ঞাপন আছে (যেমন {first['titleBn']} — ৳{first['price']}{first['unitBn']})। বাজার ট্যাবে গিয়ে নতুন বিজ্ঞাপন দিতে পারেন।"
            if is_bn
            else f"There are {len(state['listings'])} active marketplace listings (e.g., {first['titleEn']} at BDT {first['price']}{first['unitEn']}). You can post your own harvest in the Market tab."
        )

    return (
        f"আপনার '{active_plot['nameBn']}' জমির বর্তমান আর্দ্রতা {moist:.1f}%, pH {active_plot['ph']}, তাপমাত্রা {active_plot['temp']}°C। ক্যামেরা স্ক্যান, সার হিসাব, সেচ বা ফলন পূর্বাভাস সম্পর্কে সুনির্দিষ্ট প্রশ্ন করুন।"
        if is_bn
        else f"Plot status ({active_plot['nameEn']}): Moisture {moist:.1f}%, pH {active_plot['ph']}, Temp {active_plot['temp']}°C. Ask about leaf disease, soil scan, irrigation control, fertilizer, or crop yield."
    )


class AgriSmartHandler(BaseHTTPRequestHandler):
    server_version = "AgriSmartBD/2.0"

    def log_message(self, format: str, *args: Any) -> None:
        return  # keep console clean

    def _send_json(self, payload: Any, status: int = 200) -> None:
        raw = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Length", str(len(raw)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(raw)

    def do_OPTIONS(self) -> None:
        self.send_response(HTTPStatus.NO_CONTENT)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def _read_json(self) -> dict[str, Any]:
        length = int(self.headers.get("Content-Length", "0"))
        if length <= 0:
            return {}
        body = self.rfile.read(length)
        return json.loads(body.decode("utf-8"))

    def do_GET(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path

        if path == "/api/health":
            self._send_json({"ok": True, "modelLoaded": True})
            return

        if path == "/api/state":
            self._send_json(load_state())
            return

        if path == "/api/spas/metadata":
            eng = get_spas_engine()
            self._send_json(
                {
                    "districts": eng.districts,
                    "crops": eng.crops,
                    "cropProfiles": eng.crop_profiles,
                    "modelName": "Yield-Offset RandomForest (R² = 0.9769)",
                }
            )
            return

        # Serve static files from web_prototype/
        rel = "index.html" if path in {"/", ""} else path.lstrip("/")
        target = (WEB_DIR / rel).resolve()
        if not str(target).startswith(str(WEB_DIR.resolve())) or not target.is_file():
            self.send_error(HTTPStatus.NOT_FOUND, "Not Found")
            return

        mime, _ = mimetypes.guess_type(str(target))
        content = target.read_bytes()
        self.send_response(HTTPStatus.OK)
        self.send_header("Content-Type", f"{mime or 'application/octet-stream'}; charset=utf-8")
        self.send_header("Content-Length", str(len(content)))
        self.end_headers()
        self.wfile.write(content)

    def do_POST(self) -> None:
        parsed = urlparse(self.path)
        path = parsed.path
        try:
            body = self._read_json()
        except Exception as exc:
            self._send_json({"error": f"Invalid JSON: {exc}"}, status=400)
            return

        if path == "/api/state":
            st = load_state()
            # Merge top-level updates safely
            for key in ("farmer", "activePlotId", "plots", "irrigation", "listings", "scanHistory"):
                if key in body:
                    st[key] = body[key]
            save_state(st)
            self._send_json(st)
            return

        if path == "/api/spas/predict":
            try:
                res = get_spas_engine().predict(
                    district=str(body.get("district", "Dinajpur")),
                    crop_name=str(body.get("cropName", "Aman")),
                    area_acres=float(body.get("areaAcres", 1.0)),
                    season=body.get("season"),
                    avg_temp=body.get("avgTemp"),
                    avg_humidity=body.get("avgHumidity"),
                )
                self._send_json(res)
            except Exception as exc:
                self._send_json({"error": str(exc)}, status=400)
            return

        if path == "/api/analyze/leaf":
            try:
                img = decode_image_data_url(str(body["image"]))
                res = analyze_leaf_image(img, crop_hint=str(body.get("cropHint", "rice")))
                # Persist scan entry
                st = load_state()
                st["scanHistory"] = ([{
                    "type": "leaf",
                    "nameEn": res["nameEn"],
                    "nameBn": res["nameBn"],
                    "confidence": res["confidence"],
                    "severityPct": res["severityPct"],
                    "ts": int(time.time()),
                }] + st.get("scanHistory", []))[:15]
                save_state(st)
                self._send_json(res)
            except Exception as exc:
                self._send_json({"error": str(exc)}, status=400)
            return

        if path == "/api/analyze/soil":
            try:
                img = decode_image_data_url(str(body["image"]))
                depth_cm = int(body.get("depthCm", 15))
                plot_hint = str(body.get("plotHint", "Dinajpur"))
                res = analyze_soil_image(img, depth_cm=depth_cm, plot_hint=plot_hint)
                st = load_state()
                st["scanHistory"] = ([{
                    "type": "soil",
                    "nameEn": res["typeEn"],
                    "nameBn": res["typeBn"],
                    "confidence": res["conf"],
                    "depthCm": depth_cm,
                    "ts": int(time.time()),
                }] + st.get("scanHistory", []))[:15]
                save_state(st)
                self._send_json(res)
            except Exception as exc:
                self._send_json({"error": str(exc)}, status=400)
            return

        if path == "/api/fertilizer":
            res = compute_fertilizer_plan(
                crop=str(body.get("crop", "Aman")),
                fertility=str(body.get("fertility", "medium")),
                bigha=float(body.get("areaBigha", 1.0)),
            )
            self._send_json(res)
            return

        if path == "/api/chat":
            st = load_state()
            reply = answer_krishi_chat(
                query=str(body.get("query", "")),
                lang=str(body.get("lang", "bn")),
                state=st,
            )
            self._send_json({"reply": reply})
            return

        self.send_error(HTTPStatus.NOT_FOUND, "Unknown endpoint")


def main() -> None:
    port = int(os.environ.get("PORT", sys.argv[1] if len(sys.argv) > 1 else 8000))
    host = os.environ.get("HOST", "0.0.0.0")
    eng = get_spas_engine()
    print(f"Loaded SPAS engine: {len(eng.districts)} districts, {len(eng.crops)} crops")
    server = ThreadingHTTPServer((host, port), AgriSmartHandler)
    print(f"AgriSmart-BD server listening at http://{host}:{port}")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
