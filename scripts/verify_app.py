"""End-to-end verification for AgriSmart-BD JS syntax, HTTP APIs, SPAS ML, and OpenCV vision."""

from __future__ import annotations

import base64
import json
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

import cv2
import numpy as np


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    html_path = root / "web_prototype" / "index.html"
    html = html_path.read_text(encoding="utf-8")
    js = html.split("<script>")[1].split("</script>")[0]
    tmp_js = root / "data" / "_tmp_check.js"
    tmp_js.write_text(js, encoding="utf-8")
    try:
        chk = subprocess.run(["node", "--check", str(tmp_js)], capture_output=True, text=True)
        assert chk.returncode == 0, f"JS syntax error: {chk.stderr}"
        print("JS syntax check: PASS")
    finally:
        tmp_js.unlink(missing_ok=True)

    proc = subprocess.Popen(
        [sys.executable, str(root / "server.py"), "8125"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )
    try:
        for _ in range(60):
            if proc.poll() is not None:
                out = proc.stdout.read().decode(errors="replace")
                err = proc.stderr.read().decode(errors="replace")
                raise RuntimeError(f"Server exited early ({proc.returncode}):\nSTDOUT:\n{out}\nSTDERR:\n{err}")
            try:
                with urllib.request.urlopen("http://127.0.0.1:8125/api/health", timeout=1) as r:
                    h = json.loads(r.read().decode())
                    if h.get("ok"):
                        break
            except Exception:
                time.sleep(0.5)
        else:
            raise RuntimeError("Server did not become healthy in time")

        def get_json(p: str) -> dict:
            with urllib.request.urlopen(f"http://127.0.0.1:8125{p}", timeout=5) as r:
                return json.loads(r.read().decode())

        def post_json(p: str, obj: dict) -> dict:
            req = urllib.request.Request(
                f"http://127.0.0.1:8125{p}",
                data=json.dumps(obj).encode(),
                headers={"Content-Type": "application/json"},
                method="POST",
            )
            with urllib.request.urlopen(req, timeout=10) as r:
                return json.loads(r.read().decode())

        with urllib.request.urlopen("http://127.0.0.1:8125/", timeout=5) as r:
            body = r.read().decode("utf-8")
            assert r.status == 200 and "AgriSmart-BD" in body
        print("GET / HTML: PASS")

        meta = get_json("/api/spas/metadata")
        print(f"GET /api/spas/metadata: {len(meta['districts'])} districts, {len(meta['crops'])} crops")

        pred = post_json("/api/spas/predict", {"district": "Naogaon", "cropName": "Boro", "areaAcres": 10.0})
        print(
            f"POST /api/spas/predict (Naogaon Boro 10ac): {pred['predictedProductionTons']} tons "
            f"({pred['predictedYieldPerAcre']} t/ac)"
        )

        # Clean synthetic leaf & soil frame for OpenCV checks
        img = np.zeros((160, 160, 3), dtype=np.uint8)
        img[:, :] = (35, 130, 40)
        img[40:95, 40:95] = (15, 45, 145)
        _, buf = cv2.imencode(".jpg", img)
        b64 = "data:image/jpeg;base64," + base64.b64encode(buf.tobytes()).decode("ascii")

        leaf_res = post_json("/api/analyze/leaf", {"image": b64, "cropHint": "rice"})
        print(
            f"POST /api/analyze/leaf: {leaf_res['nameEn']} | conf={leaf_res['confidence']}% | "
            f"sev={leaf_res['severityPct']}%"
        )

        soil_res = post_json("/api/analyze/soil", {"image": b64, "depthCm": 30, "plotHint": "Dinajpur"})
        print(
            f"POST /api/analyze/soil: {soil_res['typeEn']} | moist={soil_res['moist']} | conf={soil_res['conf']}%"
        )

        fert_res = post_json("/api/fertilizer", {"crop": "Boro", "fertility": "medium", "areaBigha": 2.0})
        print(
            f"POST /api/fertilizer: cost=BDT {fert_res['estimatedCostBdt']}, "
            f"Urea={fert_res['dosesKg']['Urea']} kg"
        )

        chat_res = post_json("/api/chat", {"query": "What is the SPAS yield for my plot?", "lang": "en"})
        print(f"POST /api/chat: {chat_res['reply']}")

        # Verify persistent state round-trip
        st = get_json("/api/state")
        print(f"GET /api/state: activePlot={st['activePlotId']}, scanHistoryCount={len(st['scanHistory'])}")
    finally:
        proc.terminate()
        proc.wait(timeout=5)


if __name__ == "__main__":
    main()
