#!/bin/bash
set -e
mkdir -p caseCs010
cp -r case/0 case/constant case/system caseCs010/
# Cs = (Ck^3/Ce)^0.25, so Ck = 0.0471 gives Cs of about 0.10
sed -i 's/Ck 0.094;/Ck 0.0471;/' caseCs010/constant/turbulenceProperties
grep "Ck" caseCs010/constant/turbulenceProperties
cd caseCs010
blockMesh > log.blockMesh
pimpleFoam > log.pimpleFoam
postProcess -func writeCellCentres -latestTime
