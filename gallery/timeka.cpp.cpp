//* MRGSOLVE file
#include "modelheader.h"
#ifndef MODELINCLUDEGUARD
#define INITFUN___ _model_timeka_main__
#define ODEFUN___ _model_timeka_ode__
#define TABLECODE___ _model_timeka_table__
#define _nEQ 2
#define _nPAR 5
#define GUT _A_[0]
#define CENT _A_[1]
#define GUT_0 _A_0_[0]
#define CENT_0 _A_0_[1]
#define dxdt_GUT _DADT_[0]
#define dxdt_CENT _DADT_[1]
#define CL _THETA_[0]
#define VC _THETA_[1]
#define KAMAX _THETA_[2]
#define KAT50 _THETA_[3]
#define gam _THETA_[4]
#define MODELINCLUDEGUARD
#endif

// GLOBAL VARIABLES:


double TOD = 0;
typedef double localdouble;
typedef int localint;
typedef bool localbool;
double TAD;
double KA;

// MAIN CODE BLOCK:
BEGIN_main
if(EVID==1) TOD = TIME;
END_main

// DIFFERENTIAL EQUATIONS:
BEGIN_ode
TAD  = SOLVERTIME - TOD;
KA = KAMAX*pow(TAD,gam)/(pow(KAT50,gam) + pow(TAD,gam));
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;
END_ode

// TABLE CODE BLOCK:
BEGIN_table
capture(KA);
capture(TAD);
END_table
