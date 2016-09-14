##' ---
##' title: "drop.re and zero.re"
##' author: "Kyle Baron"
##' output: 
##'   md_document:
##'     variant: markdown_github
##' ---
library(mrgsolve)
#+ echo=FALSE
library(knitr)
opts_chunk$set(comment='.', fig.path="img/no-re")

##' # About
##' This vignette shows how to take a model with `$OMEGA` and / or `$SIGMA` blocks and simulate
##' without the random effects.  This is completely done in `R` with no need to alter or re-compile the model.
##' 


##' # A model with $OMEGA
##' 
code <- '
$SET end=72, delta=0.1, request=""

$PARAM TVCL=1, TVVC=30,TVKA=1.2

$CMT GUT CENT

$ADVAN2

$MAIN
pred_CL = TVCL*exp(ETA(1));
pred_VC = TVVC*exp(ETA(2));
pred_KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2 0.72 0.3

$OMEGA
0.5

$TABLE double CP = CENT/pred_VC;
$CAPTURE CP
'


#+ message=FALSE
mod <- mread("no_re", tempdir(), code)


##' # Simulate with random effects
mod %>% ev(amt=1000) %>% mrgsim(nid=20) %>% plot

##' # Simulate without random effects
mod %>% ev(amt=1000) %>% drop.re %>% mrgsim(nid=20) %>% plot

##' # Here's what is happening
##' 
##' ## `drop.re`
mod %>% drop.re %>% revar

##' 
##' `$OMEGA` and `$SIGMA` are dropped ... as if you never put them in.  The 
##' model specification file still holds together because `ETA(n)` default 
##' to zero for `ETA(1)` to `ETA(25)`.  
##' 
##' With this approach, there is no way to get `$OMEGA` back into the model object.  Gone for good.
##' 
##' 
##' 
##' ## `zero.re`
##' 
##' Functionally the same thing
##' 
mod %>% zero.re %>% revar

##' 
##' But `$OMEGA` isn't dropped ... just zeroed out.  You __could__ re-populate that and simulate ETAs again.
##' 
##' 

##' # `sessionInfo`
sessionInfo()


