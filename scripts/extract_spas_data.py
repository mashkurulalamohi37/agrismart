"""Extract SPAS-Dataset-BD tabular data from both ReportLab PDFs and verify integrity."""

from __future__ import annotations

import re
import zlib
from pathlib import Path

import pandas as pd

COLUMNS = [
    "Area",
    "AP Ratio",
    "District",
    "Season",
    "Avg Temp",
    "Avg Humidity",
    "Crop Name",
    "Transplant",
    "Growth",
    "Harvest",
    "Production",
    "Max Temp",
    "Min Temp",
    "Max Relative Humidity",
    "Min Relative Humidity",
]

COL_X = [
    2.5,
    48.85201,
    113.7448,
    178.6376,
    224.9896,
    264.3889,
    308.4233,
    375.6337,
    433.5737,
    505.4193,
    565.6769,
    623.6169,
    660.6985,
    697.7801,
    751.085,
]


def unescape_pdf_str(raw_bytes: bytes) -> str:
    """Decode PDF literal string escapes (octal and backslash escapes)."""
    out = bytearray()
    i = 0
    n = len(raw_bytes)
    while i < n:
        b = raw_bytes[i]
        if b == 0x5C and i + 1 < n:  # backslash
            nxt = raw_bytes[i + 1]
            # Check octal \ddd
            if 48 <= nxt <= 55:
                oct_digits = bytes([nxt])
                j = i + 2
                while j < n and len(oct_digits) < 3 and 48 <= raw_bytes[j] <= 55:
                    oct_digits += bytes([raw_bytes[j]])
                    j += 1
                out.append(int(oct_digits, 8))
                i = j
                continue
            mapping = {
                ord("n"): 10,
                ord("r"): 13,
                ord("t"): 9,
                ord("b"): 8,
                ord("f"): 12,
                ord("("): ord("("),
                ord(")"): ord(")"),
                ord("\\"): ord("\\"),
            }
            if nxt in mapping:
                out.append(mapping[nxt])
                i += 2
                continue
        out.append(b)
        i += 1
    # ReportLab WinAnsiEncoding maps 0x92 -> U+2019 right single quotation mark
    return out.decode("cp1252", errors="replace")


def nearest_col_idx(x: float) -> int:
    best_i = 0
    best_d = abs(x - COL_X[0])
    for i, cx in enumerate(COL_X[1:], start=1):
        d = abs(x - cx)
        if d < best_d:
            best_d = d
            best_i = i
    if best_d > 5.0:
        raise ValueError(f"Unexpected cell x-coordinate {x} (min dist {best_d})")
    return best_i


# Matches PDF string literal with backslash escapes
CELL_RE = re.compile(
    rb"BT 1 0 0 1 ([0-9.+-]+) ([0-9.+-]+) Tm \(((\\.|[^\\)])*)\) Tj T\* ET",
    re.S,
)

STREAM_HDR_RE = re.compile(rb"<<\s*/Length\s+(\d+)\s*/Filter\s*/FlateDecode\s*>>\s*stream\r?\n")


def extract_pdf_table(pdf_path: Path) -> pd.DataFrame:
    raw = pdf_path.read_bytes()
    all_rows: list[list[str]] = []
    matches = list(STREAM_HDR_RE.finditer(raw))
    if not matches:
        raise ValueError(f"No FlateDecode streams found in {pdf_path.name}")

    for page_idx, sm in enumerate(matches, start=1):
        length = int(sm.group(1))
        start = sm.end()
        compressed = raw[start : start + length]
        dec = zlib.decompress(compressed)
        marker = b"BT /F1 6.2 Tf 12 TL ET"
        pos = dec.find(marker)
        if pos == -1:
            raise ValueError(f"Missing data font marker on page {page_idx} of {pdf_path.name}")
        body = dec[pos + len(marker) :]

        rows_by_y: dict[float, list[str]] = {}
        matched_spans: list[tuple[int, int]] = []
        for m in CELL_RE.finditer(body):
            matched_spans.append((m.start(), m.end()))
            x = float(m.group(1))
            y = round(float(m.group(2)), 3)
            val = unescape_pdf_str(m.group(3)).strip()
            col_idx = nearest_col_idx(x)
            if y not in rows_by_y:
                rows_by_y[y] = [""] * len(COLUMNS)
            if rows_by_y[y][col_idx]:
                rows_by_y[y][col_idx] += " " + val
            else:
                rows_by_y[y][col_idx] = val

        # Sanity check: ensure no unmatched Tj text operators exist in body
        tj_count = body.count(b"Tj")
        if tj_count != len(matched_spans):
            raise ValueError(
                f"Page {page_idx}: Tj count ({tj_count}) != matched cells ({len(matched_spans)})"
            )

        # Sort top-to-bottom (descending y)
        for y in sorted(rows_by_y.keys(), reverse=True):
            all_rows.append(rows_by_y[y])

    return pd.DataFrame(all_rows, columns=COLUMNS)


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    csv_pdf = root / "data" / "SPAS-Dataset-BD-csv.pdf"
    xlsx_pdf = root / "data" / "SPAS-Dataset-BD-xlsx.pdf"

    df_csv = extract_pdf_table(csv_pdf)
    df_xlsx = extract_pdf_table(xlsx_pdf)

    print(f"Dataset 1 (csv PDF):  shape={df_csv.shape}")
    print(f"Dataset 2 (xlsx PDF): shape={df_xlsx.shape}")

    identical = df_csv.equals(df_xlsx)
    print(f"Identical cell-for-cell: {identical}")
    if not identical:
        diff_mask = df_csv != df_xlsx
        num_diffs = int(diff_mask.values.sum())
        print(f"Differing cells: {num_diffs}")
        diff_locs = list(zip(*diff_mask.to_numpy().nonzero()))[:20]
        for r, c in diff_locs:
            print(f"  row={r} col={COLUMNS[c]}: csv={df_csv.iat[r, c]!r} vs xlsx={df_xlsx.iat[r, c]!r}")

    out_csv = root / "data" / "SPAS-Dataset-BD.csv"
    df_csv.to_csv(out_csv, index=False, encoding="utf-8")
    print(f"Saved extracted CSV to {out_csv}")


if __name__ == "__main__":
    main()
