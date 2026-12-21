# User evaluation protocol (A/B)

A short within-subject comparison of the user's **usual pen** with **HOLD-ON**.
Adapt it with the supervising therapist and follow your institution's ethics and
consent requirements. Record only anonymised IDs.

## Participants

- Inclusion: diagnosis affecting handwriting (e.g. CP, MACS I–IV), can sit supported at a desk.
- Record: anonymised ID, age band, MACS level, hand used, current writing aid.

## Session (about 30 min)

1. **Familiarisation:** 5 min free drawing and writing with HOLD-ON (fit size, weight, strap).
2. **Trials:** two blocks, in counterbalanced order (half the participants start with the standard pen):
   - Copy a fixed sentence (e.g. a pangram suited to the language) for **2 minutes**.
   - During copying, measure grip force on the pen if a force sensor is available.
3. Rest 3 min between blocks.
4. Repeat on a second day for test–retest (`session` = 2).

## Measures (one row per trial)

| Column | How to measure |
|---|---|
| `letters_per_min` | Letters written ÷ 2 min |
| `legibility_pct` | % of letters a blinded rater can read |
| `grip_force_N` | Mean force on the pen: wrap the FSR of the Handheld Force Measuring Device under the thumb pad, or use the user's own estimate |
| `comfort_1to5` | 5-point Likert ("How comfortable was the pen?"), with picture scale for children |
| `fatigue_borg_0to10` | Borg CR10 at the end of the trial |
| `pen_drops` | Number of times the pen was dropped or had to be re-gripped with the other hand |

Use `analysis/data/template_trials.csv` for the column layout. `condition` is
`standard` or `holdon`.

## Analysis

```bash
python analysis/evaluate.py analysis/data/template_trials.csv --out analysis/output
```

For each measure the script averages trials per participant and condition, runs a
Wilcoxon signed-rank test, and reports the rank-biserial effect size. It also
breaks writing speed down by MACS level.
