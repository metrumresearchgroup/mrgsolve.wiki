##' ---
##' author: "Metrum Research Group, LLC"
##' date: ""
##' title: "PK model with analytical solution"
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
knitr::opts_chunk$set(fig.align="center")

##' # Two compartment model with analytical solution
##' 
##' * Set `pred_CL`, `pred_V2`, `pred_Q`, and `pred_V3` in `$MAIN`
##' * Optionally set `pred_KA` (if model has first-order absorption)
##' * You __must__ declare 3 compartments
##'     * You chose the names
##'     * First: dosing depot, second: central, third: peripheral
##' * Include `$ADVAN4` block
##' * For one compartment model
##'     * Include `$ADVAN2` block
##'     * Set `pred_CL`, `pred_VC`, and maybe `pred_KA`
##' 
code <- '
$PARAM TVCL=2.5, TVVC=80, TVQ =8, TVVP = 100, TVKA=1

$CMT GUT CENT PERIPH

$ADVAN4

$MAIN
pred_CL = TVCL*exp(ETA(1));
pred_V2 = TVVC;
pred_Q =  TVQ;
pred_V3 = TVVP*exp(ETA(2));
pred_KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2
0.4 0.5
0.1 0.1 0.2

$TABLE table(CP) = CENT/pred_V2;
'

#+ message=FALSE
mod <- mread("analytical", tempdir(), code)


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



##' `sessionInfo`
sessionInfo()



