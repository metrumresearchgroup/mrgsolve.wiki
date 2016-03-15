
$PARAM CL=1, VC=20 
KAMAX = 1.1, KAT50 = 12, gam=5.1

$CMT GUT CENT

$GLOBAL double TOD = 0;

$MAIN  if(EVID==1) TOD = TIME;

$ODE 
double TAD  = SOLVERTIME - TOD;
double KA = KAMAX*pow(TAD,gam)/(pow(KAT50,gam) + pow(TAD,gam));

dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;

$CAPTURE KA TAD
 
