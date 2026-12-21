# Design rationale

## The problem

Many people with cerebral palsy (CP) have spasticity, reduced selective finger
control, tremor or dyskinesia, and weak or poorly graded grip. A standard pen
(about 8–10 mm, round, smooth, light) then causes:

- **Excess grip force** to keep control, which leads to early fatigue and pain.
- **Rolling and slipping**, so the pen is re-gripped often or dropped.
- **Uncontrolled movement** at the tip, which makes writing hard to read.
- **Inconsistent finger placement** from one session to the next, which slows learning.

Function is often classified with the **Manual Ability Classification System (MACS I–V)**.
HOLD-ON targets MACS I–III for tripod or adapted-tripod writing, and MACS III–IV
with the palm knob and strap.

## Design decisions

| Requirement | Decision | Parameter |
|---|---|---|
| Lower grip force | Larger effective diameter (24–36 mm) | `size`, `custom_grip_d` |
| Prevent rolling, cue orientation | Rounded-triangle section; lobes become natural finger rests | `lobe_round_ratio` |
| Repeatable finger placement | Thumb, index and middle dimples on the flats, mirrored for left hand | `hand`, `dimple_depth` |
| Secure hold with weak grip | Circumferential ribs 0.6 mm deep at 3 mm pitch | `rib_*` |
| Damp tremor | Removable mass in three axial cavities, 0–40 g | `weight_*` |
| Users without a tripod grasp | Palm knob for a palmar grasp, strap tunnel for a hand strap | `top = "knob"`, `strap_*` |
| Low running cost | Standard Parker G2-style or generic 3 mm refills | `refill` |
| Easy to change refill | Top-loading channel, press-fit top with crush ribs | `clearance` |
| Can stand upright on a desk | Flat top on the knob | — |
| Customisable by non-engineers | One OpenSCAD file, Customizer annotations, batch script | — |

### Grip profile

The grip swells from 80 % to 100 % of its size over the first 35 % of its length
(where the fingers sit). It stays full size to 75 %, then tapers 10 % toward the top
so the web space of the hand isn't forced open. The nose is a short cone to a 9 mm
tip, so the user can still see the writing point.

### Weights

Added mass raises the pen's inertia, which filters out high-frequency
involuntary movement. Too much makes the pen tiring to lift. Start with **no
weight**, then try one rod at a time (about 13 g per 6 × 60 mm steel rod).
Spreading the mass between the lobes keeps the balance centred.

### Wall thickness

The script keeps at least 1.2 mm of wall between each weight hole and the refill
channel, and 1.6 mm to the outer skin. If a custom size is too small, the
weight-hole diameter shrinks automatically. An `assert` stops the build if there is
no room.

