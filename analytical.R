##' ---
##' output: 
##'   md_document:
##'     variant: markdown_github
##' 
##' ---
##' 

#+ echo=FALSE
library(knitr)
opts_chunk$set(comment='.')


#+ message=FALSE
library(mrgsolve)
library(rbenchmark)
library(dplyr)
library(magrittr)

#+ echo=FALSE
knitr::opts_chunk$set(fig.align="center", fig.path="img/analytical-")

##' # Two compartment model with analytical solution
##' 
##' * Use `$PKMODEL`, with `ncmt = 2`
##' * Must specify `depot = TRUE` for dosing compartment
##' * For 2-compartment model, the default parameterization is: `CL/V2/Q/V3`; add `KA` if `depot = TRUE`

code <- '
$PARAM TVCL=2.5, TVVC=80, TVQ =8, TVVP = 100, TVKA=1

$CMT GUT CENT PERIPH

$PKMODEL ncmt=2, depot=TRUE

$MAIN
double CL = TVCL*exp(ETA(1));
double V2 = TVVC;
double Q =  TVQ;
double V3 = TVVP*exp(ETA(2));
double KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2
0.4 0.5
0.1 0.1 0.2

$TABLE double CP = CENT/V2;

$CAPTURE CP
'

#+ message=FALSE
mod <- mcode("analytical-2", code)


##' # A population data set
data <- expand.ev(ID=1:10, amt=1000, cmt=2, rate=50, ii=48, addl=4)
#+
##' # Simulate
set.seed(1987)
#+
mod %>% 
  data_set(data) %>% 
  Req(CP) %>%
  mrgsim(end=480) %>% 
  plot


##' # One compartment model
##' 
##' * The default parameterization is `CL/V` and `KA` if `depot=TRUE`
##' * In this example, we change the parameterization to `CLi/Vi/KAi` by setting `trans=11`
##' 
##' 

code <- '
$PARAM CL=2.5, V=80, KA=1

$CMT GUT CENT 

$PKMODEL ncmt=1, depot=TRUE, trans=11

$MAIN
double CLi = CL*exp(ETA(1));
double Vi =  V;
double KAi = KA*exp(ETA(2));

$OMEGA cor=TRUE
0.2
0.4 0.5

$TABLE double CP = CENT/V;

$CAPTURE CP
'

#+ message=FALSE
mod <- mcode("analytical-1", code)

set.seed(1987)
#+
mod %>% 
  data_set(data) %>% 
  Req(CP) %>%
  mrgsim(end=480) %>% 
  plot


##' # Use `pkmodel()` for simple PK model implementation
##' 
mod <- pkmodel(ncmt=2, depot=TRUE) %>% Req(CP)

#+
param(mod)

#+ 
init(mod)
#+

mod %>%
  param(V2 = 12, V3 = 200, Q=1) %>%
  ev(amt=800, rate=4, cmt=2) %>%
  mrgsim(end=3*480, delta=0.1) %>%
  plot(log(CP) ~ .)

  



##' `sessionInfo`
sessionInfo()



