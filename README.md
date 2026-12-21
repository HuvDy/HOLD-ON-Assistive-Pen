# HOLD-ON Assistive Pen

![CI](https://github.com/HuvDy/HOLD-ON-Assistive-Pen/actions/workflows/ci.yml/badge.svg)
![design](https://img.shields.io/badge/design-CC%20BY%204.0-lightgrey)
![code](https://img.shields.io/badge/code-MIT-blue)
![OpenSCAD](https://img.shields.io/badge/CAD-OpenSCAD-F9D72C)

An open-source, 3D-printable **ergonomic pen for people with cerebral palsy** and other
conditions that affect grip and fine motor control. The model is fully parametric: a
therapist or maker can size it to the user's hand, pick left/right handed finger
positions, and choose a refill that is easy to buy locally.

<p align="center"><img src="docs/images/hero.png" width="640" alt="HOLD-ON pen: assembly and half-section"></p>

## Design features

| Feature | Why it helps |
|---|---|
| **Tri-lobed grip**, 24 / 30 / 36 mm | Doesn't roll in the hand, guides a tripod grasp, and a larger diameter needs less grip force |
| **Handed finger and thumb dimples** | The fingers land in the same place every time, which helps motor learning |
| **Anti-slip ribs** over the grip zone | Grip stays secure with low or uneven force and with sweaty hands |
| **Weight cavities** (3 × Ø6.5 mm) | About 40 g of steel rod damps tremor and involuntary movement; the weight can be adjusted per user |
| **Palm knob** with strap tunnel | Supports a palmar (fist) grasp; a 25 mm hook-and-loop strap keeps the pen in the hand |
| **Standard refills**: Parker G2-style or generic 3 mm | Cheap and easy to replace, loaded from the top |
| **Tool-free refill change** | The knob or cap press-fits on crush ribs and its pusher keeps the refill seated |
| **Engraved "HOLD-ON" label** | Shows the user which way to hold the pen |

Rationale and the clinical background are in [docs/design-rationale.md](docs/design-rationale.md).

## Quick start

### Print a ready-made variant

```bash
python tools/build_variants.py --size M --hand right --refill parker   # → build/*.stl
```

Or open `cad/hold_on_pen.scad` in [OpenSCAD](https://openscad.org) and use the
**Customizer** panel (size, hand, refill, knob/cap, label).

| Part | File pattern | Print orientation |
|---|---|---|
| Body | `holdon_<S|M|L>_<right|left>_<refill>_body.stl` | Upright, nose down, on a brim |
| Palm knob | `holdon_<size>_<refill>_knob.stl` | Flat top on the bed (already rotated) |
| Flat cap | `holdon_<size>_<refill>_cap.stl` | Flat face on the bed (already rotated) |

Recommended settings: PETG or PLA, 0.2 mm layers, 4 walls, 25 % gyroid. TPU 95A for the
knob gives a softer feel. Full guide: [docs/printing-and-assembly.md](docs/printing-and-assembly.md).

### Assemble

1. Optional: push 6 mm steel rods (cut to ≤ 60 mm) or stacked 6 mm BBs into the three weight holes. A drop of glue keeps them from rattling.
2. Drop the refill in from the top, tip first, until it seats in the nose.
3. Press the knob or cap on. Its pusher holds the refill in place.

### Sizing guide

| Size | Grip across lobes | Typical user |
|---|---|---|
| S | 24 mm | Children 5–9 y, or users who keep a tripod grasp |
| M | 30 mm | Older children and adults, the default |
| L | 36 mm | Adults with limited finger flexion, or a palmar or fist grasp |

Set `size = "custom"` and enter `custom_grip_d` / `custom_grip_len` for anything else.

## Evaluating the pen with users

[docs/evaluation-protocol.md](docs/evaluation-protocol.md) describes a short A/B protocol: a
standard pen against HOLD-ON, measuring writing speed, legibility, grip force,
comfort, fatigue and pen drops. Record trials in `analysis/data/template_trials.csv`, then run:

```bash
pip install -r requirements.txt
python analysis/evaluate.py analysis/data/template_trials.csv
```

This produces `analysis/output/report.md` with paired Wilcoxon tests, effect sizes and plots.
Grip force on the pen can be measured with the companion
[Handheld Force Measuring Device](https://github.com/HuvDy/Handheld-Force-Measuring-Device).

> `analysis/data/example_trials.csv` is **synthetic demo data** that shows the
> pipeline works. It is not a study result.

## Repository layout

```
cad/hold_on_pen.scad      parametric model (body, knob, cap, assembly, section)
tools/build_variants.py   batch STL export of all 24 variants + manifest
analysis/                 evaluation script, data template, synthetic example
docs/                     design rationale, printing & assembly, evaluation protocol
.github/workflows/ci.yml  renders every variant and runs the analysis on each push
```

## Safety

- The pen is a **writing aid**, not a medical device. A therapist should check fit and the
  amount of added weight for each user.
- Check the print for sharp edges and loose layers. Sand the nose smooth.
- Weights must be fully enclosed. Small parts such as BBs are a choking hazard: glue them in.

## Licence

Design files (`cad/`, STL outputs, images): **CC BY 4.0**, see [LICENSE-HARDWARE.md](LICENSE-HARDWARE.md).
Code (`tools/`, `analysis/`): **MIT**, see [LICENSE](LICENSE).
