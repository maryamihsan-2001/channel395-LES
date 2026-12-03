#!/bin/bash
set -e
mkdir -p case/0 case/constant case/system

foam() {  # path class object
  { echo "FoamFile { version 2.0; format ascii; class $2; object $3; }"; cat; } > "case/$1"
}

foam system/blockMeshDict dictionary blockMeshDict <<'EOF'
scale 1;
vertices (
 (0 0 0) (6.2832 0 0) (6.2832 2 0) (0 2 0)
 (0 0 3.1416) (6.2832 0 3.1416) (6.2832 2 3.1416) (0 2 3.1416)
);
blocks (
 hex (0 1 2 3 4 5 6 7) (48 64 48)
 simpleGrading (1 ((0.5 0.5 10) (0.5 0.5 0.1)) 1)
);
boundary (
 bottomWall { type wall; faces ((0 1 5 4)); }
 topWall    { type wall; faces ((3 7 6 2)); }
 inlet  { type cyclic; neighbourPatch outlet; faces ((0 4 7 3)); }
 outlet { type cyclic; neighbourPatch inlet;  faces ((1 2 6 5)); }
 back   { type cyclic; neighbourPatch front;  faces ((0 3 2 1)); }
 front  { type cyclic; neighbourPatch back;   faces ((4 5 6 7)); }
);
EOF

CYC='inlet {type cyclic;} outlet {type cyclic;} back {type cyclic;} front {type cyclic;}'

foam 0/U volVectorField U <<EOF
dimensions [0 1 -1 0 0 0 0];
internalField uniform (0.1335 0 0);
boundaryField { "(bottomWall|topWall)" {type noSlip;} $CYC }
EOF

foam 0/p volScalarField p <<EOF
dimensions [0 2 -2 0 0 0 0];
internalField uniform 0;
boundaryField { "(bottomWall|topWall)" {type zeroGradient;} $CYC }
EOF

foam 0/nut volScalarField nut <<EOF
dimensions [0 2 -1 0 0 0 0];
internalField uniform 0;
boundaryField { "(bottomWall|topWall)" {type fixedValue; value uniform 0;} $CYC }
EOF

foam constant/transportProperties dictionary transportProperties <<'EOF'
transportModel Newtonian;
nu 2e-05;
EOF

foam constant/turbulenceProperties dictionary turbulenceProperties <<'EOF'
simulationType LES;
LES
{
  LESModel Smagorinsky;
  turbulence on;
  printCoeffs on;
  delta vanDriest;   // damps eddy viscosity near the walls
  vanDriestCoeffs
  {
    delta cubeRootVol;
    cubeRootVolCoeffs { deltaCoeff 1; }
    kappa 0.41; Aplus 26; Cdelta 0.158; calcInterval 1;
  }
  SmagorinskyCoeffs { Ck 0.094; Ce 1.048; }   // Cs about 0.17
}
EOF

foam constant/fvOptions dictionary fvOptions <<'EOF'
drivingForce
{
  type meanVelocityForce;
  active yes;
  selectionMode all;
  fields (U);
  Ubar (0.1335 0 0);
}
EOF

# initial disturbances to help trigger turbulence
foam system/setExprFieldsDict dictionary setExprFieldsDict <<'EOF'
expressions
(
  U
  {
    field U;
    dimensions [0 1 -1 0 0 0 0];
    expression
    #{
      vector(
        0.2*(1 - pow(pos().y()-1, 2))
          + 0.02*sin(10*pos().z())*sin(2*pos().x()),
        0.01*sin(3*pos().x())*sin(8*pos().z())*(1 - pow(pos().y()-1, 2)),
        0.03*sin(4*pos().x())*sin(pi()*pos().y())
      )
    #};
  }
);
EOF

foam system/controlDict dictionary controlDict <<'EOF'
application pimpleFoam;
startFrom startTime; startTime 0;
stopAt endTime; endTime 2000;
deltaT 0.2;
writeControl runTime; writeInterval 200;
purgeWrite 3;
writeFormat ascii; writePrecision 8;
timeFormat general; timePrecision 8;
runTimeModifiable true;
functions
{
  average
  {
    type fieldAverage;
    libs (fieldFunctionObjects);
    timeStart 1000;
    writeControl writeTime;
    fields ( U { mean on; prime2Mean on; base time; } );
  }
}
EOF

foam system/fvSchemes dictionary fvSchemes <<'EOF'
ddtSchemes { default backward; }
gradSchemes { default Gauss linear; }
divSchemes
{
  default none;
  div(phi,U) Gauss linear;
  div((nuEff*dev2(T(grad(U))))) Gauss linear;
}
laplacianSchemes { default Gauss linear corrected; }
interpolationSchemes { default linear; }
snGradSchemes { default corrected; }
wallDist { method meshWave; }
EOF

foam system/fvSolution dictionary fvSolution <<'EOF'
solvers
{
  p { solver GAMG; smoother GaussSeidel; tolerance 1e-6; relTol 0.05; }
  pFinal { $p; relTol 0; }
  "(U|UFinal)" { solver smoothSolver; smoother symGaussSeidel; tolerance 1e-7; relTol 0; }
}
PIMPLE
{
  nOuterCorrectors 1; nCorrectors 2; nNonOrthogonalCorrectors 0;
  pRefCell 0; pRefValue 0;
}
EOF

cd case
blockMesh
checkMesh
setExprFields
pimpleFoam > log.pimpleFoam
postProcess -func writeCellCentres -latestTime
