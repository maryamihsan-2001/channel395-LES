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
TODO: Re_tau, plots, and comparison with DNS (Moser, Kim and Moin, 1999)

## Limitations
TODO

## References and credits
- The benchmark follows the classic channel flow case, also found in the
  OpenFOAM channel395 tutorial
- Moser, Kim and Moin (1999), Physics of Fluids 11, 943
- Note any AI assistance used for the initial scripts
