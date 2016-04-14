##' ---
##' author: "Metrum Research Group, LLC"
##' date: ""
##' title: "$NMXML"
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
knitr::opts_chunk$set(fig.align="center",fig.path="img/nmxml-")

##' #`$NMXML`
##' 
##' There is a NONMEM run embedded in the `mrgsolve` package
##' 
path <- file.path(path.package("mrgsolve"),"nonmem")
list.files(path, recursive=TRUE)

##' 
##' We can create a `mrgsolve` control stream that will import `THETA`, `OMEGA` and 
##' `SIGMA` from that run using the `$NMXML` code block.
##' 
##' 

code <- '
$NMXML
run = 1005
project=get("path", .GlobalEnv)
theta=TRUE, omega=TRUE,sigma=TRUE
olabels = s(ECL, EVC, EKA)
slabels = s(PROP, ADD)

$MAIN
pred_CL = THETA1*exp(ECL);
pred_V2 = THETA2*exp(EVC);
pred_KA = THETA3*exp(EKA);
pred_Q = THETA4;
pred_V3 = THETA5;

$ADVAN4
$CMT GUT CENT PERIPH

$TABLE
table(CP) = (CENT/pred_V2)*(1+PROP) + ADD;

$SET delta=0.1, end=96
'

##' __NOTE__: in order to use this code, we need to install the `XML` package.

#+
mod <- mcode("nmxml", code, warn=FALSE ,quiet=TRUE)
#+
mod
#+
param(mod)
#+
revar(mod)
#+

##' Infusion into `GUT`
set.seed(2922)
#+
mod %>%
  ev(amt=1000, rate=1000/36, cmt="GUT") %>%
  mrgsim(nid=10) %>%
  plot

#+
devtools::session_info()







