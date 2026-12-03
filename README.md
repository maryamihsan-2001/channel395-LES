# LES of turbulent channel flow (Re_tau ~ 395)

A learning project using OpenFOAM (pimpleFoam) and the Smagorinsky model
with van Driest damping.

## Setup
- Domain: 2πδ × 2δ × πδ, with δ = 1
- Mesh: 48 × 64 × 48, refined at the walls
- Periodic in x and z, no-slip walls
- Constant bulk velocity of 0.1335 m/s
- Averaging from t = 1000 s to 2000 s

## Run
    bash create_case.sh
    python3 plot.py

## Results
| Case | Re_tau |
|---|---|
| DNS (MKM) | 392 |
| Cs = 0.17 | 367 |
| Cs = 0.10 | FILL IN |

![Mean velocity](compare_U.png)
![RMS](compare_rms.png)

Cs = 0.10 matches DNS better in the buffer layer and u rms peak height.
Cs = 0.17 is closer in the outer mean velocity. Both underpredict v and w rms.

## Study setup
The Cs = 0.10 case started from the final base field, ran for 1000 s and was
set to average from 300 s. It was interrupted and resumed from 800 s.

## Limitations
- One coarse mesh, no grid independence study
- Shorter averaging for Cs = 0.10
- Plotted rms values are resolved fluctuations only

## Run order
create_case.sh, run_study.sh, then plot.py and compare.py
(needs numpy, matplotlib and the MKM chan395 data files)

## References and credits
-git add README.md run_study.sh .gitignore *.png
git commit -m "Add Cs study, DNS comparison and results"
git push
