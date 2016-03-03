##' ---
##' author: "Metrum Research Group, LLC"
##' date: ""
##' title: "Simulate `ipred`"
##' output: 
##'   html_document:
##'     toc: yes
##'     theme: united
##'     keep_md: TRUE
##' 
##' ---

#+ message=FALSE
library(MASS)
library(mrgsolve)
library(dplyr)
library(knitr)
opts_chunk$set(comment='.', fig.align="center", fig.width=6, fig.height=4)

#+ results="hide"
data(extran3)
data <- extran3 %>% dplyr::select(-CL,-VC,-KA)
ipar <- extran3 %>% dplyr::select(ID,CL,VC,KA) %>% distinct(ID)


##' # Example model
mod <- mrgsolve:::house()

mod %>% Req(CP) %>% ev(amt=1000) %>% mrgsim %>% plot


##' # Approach 1
##' 
##' Our starting material consists of post-hoc EBE
head(ipar)

##' Notice that I have `CL`, `VC` and `KA` already in the parameter list
param(mod)

##' And my full (includes observations) NONMEM data set
##' 
head(data)

##' Pass `ipar` in with `idata_set` and `data` with `data_set`

out1 <- 
  mod %>%
  idata_set(ipar) %>%
  data_set(data) %>%
  Req(DV) %>%
  mrgsim 

out1 %>% plot


##' # Approach 2
##' Merge `ipar` on to `data`.  This is same idea as two-stage PK/PD modeling: you ran the PK
##' model and have the EBEs for PK parameters.  You attach them to the data set and simulate to estimate 
##' the PD model.  Maybe your application, you just want to get the PK back.  Same idea ...
##' Now, we just pass that data set in via `data_set`

dat <- left_join(data,ipar)
#+
head(dat)
#+
out2 <- 
  mod %>%
  data_set(dat) %>%
  Req(DV) %>%
  mrgsim

head(out2)


##' In this setup, approach 1 and approach 2 give identical results
#+
identical(out1@data, out2@data)

##' # Try dropping the observation records from `dat`
##' 

doses <- dat %>% filter(evid !=0)

#+
doses

##' Now, simulate and let mrgsolve fill in the observations; might be useful if you have really sparse observations.  We do this for VPCs and 
##' individual plots of `DV`, `IPRED`, and `PRED`.

out3 <- 
  mod %>%
  data_set(doses) %>%
  Req(DV) %>%
  mrgsim(delta=0.1, end=240)

out3 %>% plot


##' # Approach 3
##' 
##' I don't have a great pre-coded example for this, so I'll have to simulate some of this now. But you might be better set up to
##' do it like this.
##' 
##' * Put `ETA1` and `ETA2` into `$PARAM`
##' * You will pass in the `ETA` value from NONMEM and let
##' the covariate model do the work rather than passing in 
##' the computed post-hoc parameters
##' * The way this is set up, you need to zero out either `ETA1` and `ETA2` or `ETA(1)` and `ETA(2)` (see below)
##' 

code <- '

$PARAM TVCL=1, TVVC=20, TVKA=1.2, ETA1 = 0, ETA2 = 0, WT=70
$CMT GUT CENT
$ADVAN2

$MAIN
pred_CL = TVCL*pow(WT/70,0.75)*exp(ETA1 + ETA(2));
pred_VC = TVVC*pow(WT/70,1);
pred_KA = TVKA*exp(ETA2 + ETA(2));

$OMEGA
1 2
$TABLE table(DV) = CENT/pred_VC;
'
#+ message=FALSE
mod <- mread("approach3", tempdir(),code)

##' I'm just going to simulate this:
set.seed(111) 
myetas <- 
  mvrnorm(5, c(ETA1=0,ETA2=0), mrgsolve::cmat(0.2, 0.7,0.3)) %>% 
  as.data.frame %>% 
  mutate(ID=1:nrow(.))

head(myetas)

##' Now, you can do it like approach 1 or 2 above:
##' 

etadata <- left_join(data,myetas)

#+
head(etadata)

##' But the key is we put `ETA1` and `ETA2` in the parameter list and pass those data items on either the full data set (with doses)
##' or boil it down to one ID per row and pass it in with `idata_set`
##' 
##' Now simulate.  We want to simulate with `ETA1` and `ETA2`, not `ETA(1)` and `ETA(2)` so use `drop.re` to drop `$OMEGA`
out4 <- 
  mod %>% 
  data_set(etadata) %>%
  Req(DV) %>%
  drop.re %>%
  mrgsim

plot(out4)






##' Let `mrgsolve` fill in the observations
out5 <- 
  mod %>% 
  data_set(etadata, evid==1) %>%
  Req(DV) %>%
  drop.re %>%
  mrgsim(end=240,delta=0.1)

plot(out5)















