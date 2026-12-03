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
| Case | Ck | Re_tau | Error vs DNS |
|---|---|---|---|
| DNS (MKM) | - | 392 | - |
| Cs ≈ 0.17 | 0.094 | 367 | -6.4% |
| Cs ≈ 0.10 | 0.0471 | 356 | -9.2% |

Cs = 0.10 matches DNS better in the buffer layer and in u rms peak height.
Cs = 0.17 is closer in Re_tau and the outer mean velocity.
Both underpredict v and w rms.

Re_tau = u_tau δ / ν (δ = 1, ν = 2e-5). The friction velocity u_tau is estimated from the mean streamwise velocity in the first cell next to each wall, averaged over both walls: u_tau = √(ν (U₁/y₁ + U_N/(2 − y_N)) / 2).

## Plots
### Mean velocity
![Mean velocity](compare_U.png)

### RMS fluctuations
![RMS fluctuations](compare_rms.png)

## Limitations
- One coarse mesh, no grid independence study
- Bulk velocity (0.1335 m/s, nu = 2e-5) is about 3% below the DNS-matched value
- Shorter averaging for Cs = 0.10 (about 5 eddy turnovers, versus about 7)
- Plotted rms values are resolved fluctuations only

## Run
Requires OpenFOAM v2512, Python 3, numpy and matplotlib.
Place the MKM files `chan395.means` and `chan395.reystress` in the main folder.

```bash
bash create_case.sh   # builds and runs the base case (takes a long time)
bash run_study.sh     # runs the Cs = 0.10 study
python3 plot.py
python3 compare.py
```

## References and credits
- Moser, Kim and Mansour (1999), Physics of Fluids 11, 943 (DNS data)
- Benchmark follows the classic OpenFOAM channel395 case
