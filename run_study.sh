#!/bin/bash
# Cs = 0.10 study, started from the final field of the base case
set -e
mkdir -p caseCs010/0
cp -r case/constant case/system caseCs010/
cp case/2000/U case/2000/p case/2000/nut caseCs010/0/
sed -i 's/Ck 0.094;/Ck 0.0471;/' caseCs010/constant/turbulenceProperties
sed -i 's/timeStart 1000;/timeStart 300;/; s/endTime 2000;/endTime 1000;/' caseCs010/system/controlDict
cd caseCs010
blockMesh > log.blockMesh
pimpleFoam > log.pimpleFoam
postProcess -func writeCellCentres -latestTime
