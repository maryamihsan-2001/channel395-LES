# LES of turbulent channel flow (Re_tau ~ 395)

A learning project using OpenFOAM v2512 (pimpleFoam) and the Smagorinsky
model with van Driest damping.

## Setup
- Domain: 2πδ × 2δ × πδ, with δ = 1
- Mesh: 48 × 64 × 48, refined at the walls
- Periodic in x and z, no-slip walls
- Constant bulk velocity of 0.1335 m/s
- Base case (Cs ≈ 0.17): run to 2000 s, averaged from 1000 s
- Study (Cs ≈ 0.10): started from the final base field, run to 1000 s,
  averaging set to start at 300 s; interrupted and resumed from 800 s (average preserved, about 700 s in total)

## Results
| Case | Re_tau |
|---|---|
| DNS (MKM) | 392 |
| Cs = 0.17 | 367 |
| Cs = 0.10 | 356 |

![Mean velocity](compare_U.png)

![RMS fluctuations](compare_rms.png)

Cs = 0.10 matches DNS better in the buffer layer and in u rms peak height.
Cs = 0.17 is closer in Re_tau and the outer mean velocity. Both underpredict v and w rms.

## Limitations
- One coarse mesh, no grid independence study
- Shorter averaging for Cs = 0.10
- Plotted rms values are resolved fluctuations only

## Run
1. `bash create_case.sh`
2. `bash run_study.sh`
3. `python3 plot.py` and `python3 compare.py`

Needs numpy, matplotlib and the MKM files chan395.means and chan395.reystress.

## References and credits
- Moser, Kim and Mansour (1999), Physics of Fluids 11, 943 (DNS data)
- Benchmark follows the classic OpenFOAM channel395 case
- Initial scripts and README draft were prepared with AI assistance (Claude)