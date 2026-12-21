#!/usr/bin/env python3
"""
build_variants.py — Export printable STL files for every HOLD-ON variant.

    python tools/build_variants.py                      # all variants → build/
    python tools/build_variants.py --size M --hand left # one family
    python tools/build_variants.py --quality draft --jobs 4
    python tools/build_variants.py --list

Requires the OpenSCAD CLI on PATH (or pass --openscad /path/to/openscad).
A manifest.csv with the parameters of every file is written alongside the STLs.
"""
from __future__ import annotations

import argparse
import concurrent.futures as cf
import csv
import itertools
import pathlib
import re
import shutil
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parents[1]
SCAD = ROOT / "cad" / "hold_on_pen.scad"

SIZES = ["S", "M", "L"]
HANDS = ["right", "left"]
REFILLS = ["parker", "generic"]
TOPS = ["knob", "cap"]


def jobs_for(sizes, hands, refills, tops):
    """Body depends on size/hand/refill; top parts depend on size/refill only."""
    jobs = []
    for size, hand, refill in itertools.product(sizes, hands, refills):
        jobs.append(dict(part="body", size=size, hand=hand, refill=refill, top="knob"))
    for size, refill, top in itertools.product(sizes, refills, tops):
        jobs.append(dict(part=top, size=size, hand="right", refill=refill, top=top))
    return jobs


def out_name(j: dict) -> str:
    if j["part"] == "body":
        return f"holdon_{j['size']}_{j['hand']}_{j['refill']}_body.stl"
    return f"holdon_{j['size']}_{j['refill']}_{j['part']}.stl"


def run(openscad: str, j: dict, outdir: pathlib.Path, quality: str) -> tuple[dict, str, float, str]:
    out = outdir / out_name(j)
    defs = []
    for k in ("part", "size", "hand", "refill", "top"):
        defs += ["-D", f'{k}="{j[k]}"']
    defs += ["-D", f'quality="{quality}"']
    t0 = time.time()
    p = subprocess.run([openscad, "-o", str(out), *defs, str(SCAD)],
                       capture_output=True, text=True)
    echo = " ".join(re.findall(r'ECHO: "(.*?)"', p.stderr))
    if p.returncode != 0 or not out.exists():
        raise RuntimeError(f"{out.name} failed:\n{p.stderr[-2000:]}")
    return j, out.name, time.time() - t0, echo


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--size", choices=SIZES, nargs="*")
    ap.add_argument("--hand", choices=HANDS, nargs="*")
    ap.add_argument("--refill", choices=REFILLS, nargs="*")
    ap.add_argument("--top", choices=TOPS, nargs="*")
    ap.add_argument("--quality", choices=["draft", "final"], default="final")
    ap.add_argument("--out", default=str(ROOT / "build"))
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--openscad", default=shutil.which("openscad") or "openscad")
    ap.add_argument("--list", action="store_true")
    a = ap.parse_args()

    jobs = jobs_for(a.size or SIZES, a.hand or HANDS, a.refill or REFILLS, a.top or TOPS)
    if a.list:
        for j in jobs:
            print(out_name(j))
        return
    if not shutil.which(a.openscad) and not pathlib.Path(a.openscad).exists():
        sys.exit("OpenSCAD not found. Install it from https://openscad.org or pass --openscad.")

    outdir = pathlib.Path(a.out)
    outdir.mkdir(parents=True, exist_ok=True)
    rows, failed = [], 0
    with cf.ThreadPoolExecutor(max_workers=a.jobs) as ex:
        futs = [ex.submit(run, a.openscad, j, outdir, a.quality) for j in jobs]
        for f in cf.as_completed(futs):
            try:
                j, name, secs, echo = f.result()
                print(f"  ✓ {name:45s} {secs:5.1f}s")
                rows.append({**j, "file": name, "echo": echo})
            except RuntimeError as e:
                failed += 1
                print(f"  ✗ {e}", file=sys.stderr)

    with open(outdir / "manifest.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=["file", "part", "size", "hand", "refill", "top", "echo"])
        w.writeheader()
        w.writerows(sorted(rows, key=lambda r: r["file"]))
    print(f"\n{len(rows)} files written to {outdir}" + (f", {failed} failed" if failed else ""))
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
