#!/usr/bin/env python3
import argparse
import io
import os
import sys
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_SRC = os.path.join(ROOT, "assets", "aprs_syms")
DEFAULT_OUT = os.path.join(ROOT, "assets", "aprs_syms_atlas", "aprs_syms.webp")

COLS = 16
ROWS = 14
CELL_SIZE = 24
CELL_PADDING = 1
CELL_STRIDE = CELL_SIZE + CELL_PADDING * 2
ATLAS_WIDTH = COLS * CELL_STRIDE
ATLAS_HEIGHT = ROWS * CELL_STRIDE
CODES = list(range(0x21, 0x7F))
OVERLAY_TABLES = list(range(0x30, 0x3A)) + list(range(0x41, 0x5B))


def load_rgba24(path):
    im = Image.open(path)
    if im.size != (CELL_SIZE, CELL_SIZE):
        raise ValueError(f"{path}: expected 24x24, got {im.size}")
    return np.array(im.convert("RGBA"), dtype=np.uint8)


def extract_glyphs(src_dir, bases):
    files = set(os.listdir(src_dir))
    zero_witness = {}
    no_zero = []
    for y in range(CELL_SIZE):
        for x in range(CELL_SIZE):
            witness = next((c for c, arr in bases.items() if arr[y, x, 3] == 0), None)
            if witness is None:
                no_zero.append((y, x))
            else:
                zero_witness[(y, x)] = witness

    glyphs = {}
    max_mae = 0.0
    checked = 0
    for t in OVERLAY_TABLES:
        ov_all = {}
        for c in CODES:
            fn = f"{t:02x}{c:02x}.png"
            if fn in files:
                ov_all[c] = load_rgba24(os.path.join(src_dir, fn))
        if not ov_all:
            raise RuntimeError(f"missing overlay table 0x{t:02x}")

        g = np.zeros((CELL_SIZE, CELL_SIZE, 4), dtype=np.uint8)
        for (y, x), c in zero_witness.items():
            if c in ov_all:
                g[y, x] = ov_all[c][y, x]
        for y, x in no_zero:
            ds = []
            os_ = []
            for c, oarr in ov_all.items():
                if bases[c][y, x, 3] == 255:
                    ds.append(bases[c][y, x, :3].astype(float))
                    os_.append(oarr[y, x, :3].astype(float))
            ds_arr = np.array(ds)
            os_arr = np.array(os_)
            d_flat = ds_arr.reshape(-1)
            o_flat = os_arr.reshape(-1)
            var_d = float(np.var(d_flat))
            if var_d > 1e-3:
                slope = float(np.cov(d_flat, o_flat)[0, 1]) / var_d
                sa = float(np.clip(1.0 - slope, 0.0, 1.0))
            else:
                sa = 1.0
            if sa > 1e-3:
                src_rgb = np.median((os_arr - (1.0 - sa) * ds_arr) / sa, axis=0)
                g[y, x, :3] = np.clip(np.round(src_rgb), 0, 255).astype(np.uint8)
                g[y, x, 3] = int(round(sa * 255))

        sa_f = g[:, :, 3:4] / 255.0
        for c, target in ov_all.items():
            checked += 1
            dst = bases[c]
            da_f = dst[:, :, 3:4] / 255.0
            out_a = sa_f + da_f * (1.0 - sa_f)
            safe_a = np.where(out_a > 0, out_a, 1.0)
            out_rgb = np.where(
                out_a > 0,
                (g[:, :, :3] * sa_f + dst[:, :, :3] * da_f * (1.0 - sa_f)) / safe_a,
                0,
            )
            pred = np.concatenate([np.round(out_rgb), np.round(out_a * 255.0)], axis=2).astype(np.uint8)
            mae = float(np.mean(np.abs(pred.astype(int) - target.astype(int))))
            if mae > max_mae:
                max_mae = mae
        glyphs[t] = g

    if max_mae >= 8.0:
        raise RuntimeError(f"reconstruction MAE too high: {max_mae:.3f}")
    return glyphs, checked, max_mae


def build_atlas(src_dir):
    primary = {c: load_rgba24(os.path.join(src_dir, f"2f{c:02x}.png")) for c in CODES}
    alternate = {c: load_rgba24(os.path.join(src_dir, f"5c{c:02x}.png")) for c in CODES}
    glyphs, checked, max_mae = extract_glyphs(src_dir, alternate)

    atlas = Image.new("RGBA", (ATLAS_WIDTH, ATLAS_HEIGHT), (0, 0, 0, 0))
    cells = [primary[c] for c in CODES] + [alternate[c] for c in CODES] + [glyphs[t] for t in OVERLAY_TABLES]
    if len(cells) != COLS * ROWS:
        raise RuntimeError(f"expected {COLS * ROWS} cells, got {len(cells)}")

    for idx, arr in enumerate(cells):
        col = idx % COLS
        row = idx // COLS
        atlas.paste(Image.fromarray(arr, "RGBA"), (col * CELL_STRIDE + CELL_PADDING, row * CELL_STRIDE + CELL_PADDING))

    buf = io.BytesIO()
    atlas.save(buf, format="WEBP", lossless=True, quality=100, method=6)
    return buf.getvalue(), checked, max_mae


def verify_existing(out_path):
    if not os.path.isfile(out_path):
        raise FileNotFoundError(out_path)
    im = Image.open(out_path).convert("RGBA")
    if im.size != (ATLAS_WIDTH, ATLAS_HEIGHT):
        raise RuntimeError(f"atlas size mismatch: expected {(ATLAS_WIDTH, ATLAS_HEIGHT)}, got {im.size}")
    arr = np.array(im, dtype=np.uint8)
    for idx in range(COLS * ROWS):
        col = idx % COLS
        row = idx // COLS
        x0 = col * CELL_STRIDE
        y0 = row * CELL_STRIDE
        cell = arr[y0 : y0 + CELL_STRIDE, x0 : x0 + CELL_STRIDE, 3]
        if cell[0, :].any() or cell[-1, :].any() or cell[:, 0].any() or cell[:, -1].any():
            raise RuntimeError(f"padding border not transparent at slot {idx}")
        if not cell[1:-1, 1:-1].any():
            raise RuntimeError(f"empty glyph at slot {idx}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", default=DEFAULT_SRC)
    parser.add_argument("--out", default=DEFAULT_OUT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    if args.check:
        verify_existing(args.out)
        if os.path.isdir(args.src):
            expected, checked, max_mae = build_atlas(args.src)
            actual = open(args.out, "rb").read()
            if actual != expected:
                raise RuntimeError("atlas out of sync with source PNGs")
            print(f"OK check: {args.out} ({len(actual)} B, audited {checked} overlays, max_mae={max_mae:.3f})")
        else:
            sz = os.path.getsize(args.out)
            print(f"OK check: {args.out} ({sz} B, {ATLAS_WIDTH}x{ATLAS_HEIGHT}, 224 cells verified)")
        return 0

    data, checked, max_mae = build_atlas(args.src)
    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    with open(args.out, "wb") as f:
        f.write(data)
    verify_existing(args.out)
    print(f"Wrote {args.out}: {len(data)} B ({ATLAS_WIDTH}x{ATLAS_HEIGHT}, audited {checked} overlays, max_mae={max_mae:.3f})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
