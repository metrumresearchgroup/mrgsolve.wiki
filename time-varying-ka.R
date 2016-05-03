##' ---
##' title: "Time varying KA"
##' author: "Kyle Baron"
##' output: 
##'   md_document:
##'     variant: markdown_github
##' ---
library(mrgsolve)
#+ echo=FALSE
library(knitr)
opts_chunk$set(comment='.', fig.path="img/time-varying-ka")

##' ### About this example
##' 
##'   * We must initialize `TOD` in `$GLOBAL` so that it has some value from the get-go
##'   * `TAD` and `KA` get declared in `$ODE` but `mrgsolve` initializes them in `$GLOBAL` so we can capture them later on
##'   * `EVID` and `TIME` are available to check; `TIME` is the "dataset" time
##'   * `SOLVERTIME` is the according to the solver (equivalent to `T` in NONMEM)
##'   * Use `TIME` in `$MAIN` and `$TABLE` and use `SOLVERTIME` in `$ODE`
##' 
##' __NOTE__ this will break down if the records don't start with a dose and when simulating multiple individuals; but a little
##' book keeping could track when the first dose happened for each individual
##' (*hint*: use `NEWIND`) and then force `KA` to be zero until the first dose.
##' 
##' 

##' ## The code
##' 
#+
code <- '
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
'
#+ message=FALSE
mod <- mread(code=code, model="timeka")
#+
out <- mod %>% ev(amt=1000, ii=72, addl=3) %>% mrgsim(end=240, delta=0.1)

#+ 
plot(out)
#+

out %>% plot(KA~.)


#+
sessionInfo()

