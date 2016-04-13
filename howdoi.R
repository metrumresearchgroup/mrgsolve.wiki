##' ---
##' title: "<center><a href='http://www.metrumrg.com'><img src='img/207490_logo_final_color.png', width=40% /></a></center>"
##' date: ""
##' author: '<h2><center>Getting Started with `mrgsolve`</center></h2><BR><HR>'
##' output: 
##'   md_document:
##'     variant: markdown_github 
##'     toc: TRUE
##' 
##' ---
##' 

##' <HR>

#+ echo=FALSE, message=FALSE
library(lattice)
library(knitr)
library(ggplot2)
library(dplyr)
opts_chunk$set(comment='.', fig.align="center", fig.path="img/howdo-")

##' Load packages required for these examples
#+ message=FALSE
library(mrgsolve)
library(dplyr)
library(ggplot2)
library(magrittr)



##' # Install `mrgsolve`
##' 
##' Important: see the `mrgsolve` installation guide for information on compilers
##' and installation of dependencies. 
##' 
##' Required packages:  `Rcpp`, `RcppArmadillo`, `dplyr`.  These packages 
##' need to be installed in order to install `mrgsolve`.  Note that `BH`, `Rcpp`, and
##' `RcppArmadillo` must be installed from source (see the installation guide).  See 
##' the package DESCRIPTION file for other "suggested" packages
##' that may be needed to execute certain specific tasks.
##' 
##' 
##' To install version `0.w.xyz`, use the `R` command
#+ eval=FALSE
install.packages("mrgsolve_0.w.xyz.tar.gz", type="source", repos=NULL)

##' # Get help

##' From `R` help files
#+ eval=FALSE
?mrgsolve
?modelspec
?exdatasets
?reserved
?update
?mrgsim
?mrgsims


##' # Get started
##' 
##' Try exporting one of the example control streams using `mrgsolve_example`.  This will create an 
##' `mrgsolve` model specification file in your working directory that you may use as a starting point
##' for your model.
##' 
#+ echo=FALSE, results="hide"
if(file.exists("pkpdExample.cpp")) file.remove("pkpdExample.cpp")


#+ message=TRUE
mrgsolve_example("pkpd")

#+
cat(readLines("pkpdExample.cpp"), sep="\n")

##' Compile and load
#+ message=FALSE
mod <- mread("pkpdExample")

##' Simulate.  In this example, we modify the initial condition of the `GUT` compartment
##' to 1000 units.
out <- mod %>% init(GUT=1000) %>% mrgsim(delta=0.1,end=168)
#+
out

plot(out)


##' # About the model specification file
##' 
##' For more information, see `?modelspec`.  A brief overview is included below.
##' 
##' 
##'   1. <font id="dsbb">`$PROB`</font> gives you a space to document the model; this text is completely ignored by `mrgsolve`.
##'   1. <font id="dsbb">`$PARAM`</font> allows you to name and set the value of input parameters.  The data items here can 
##'   either be parameters (like `CL` or `KA`) or other data items like `WT` or `FLAG`.  You must use
##'   a valid name for every parameter (avoid punctuation other than `_`) and you must assign a value.
##'   But note that items listed in `$PARAM` can be updated in `R` after the model is compiled. Parameter values
##'   are also updated when a column with the same name is included in the input data set.
##'   1. <font id="dsbb">`$CMT`</font> allows you to name the compartments in the model.  The compartment names should not
##'   conflict with parameter names.  The order in which the compartments are declared also defines the 
##'   compartment numbers (only needed for determining dosing events).
##'   1.  <font id="alert">`$MAIN`</font> functions like `$PK`, allowing you to interact with the input data and derive
##'   new variables prior to solving the differential equations on the current data record.  The code
##'   in this block must be valid C++ code, so every line must end with `;`.
##'   1.  <font id="alert">`$ODE`</font> is the code block where you can specify the differential equations.  This will be 
##'   `C++` code, so every line must end with `;`.  The left hand
##'   side is `dxtd_CMT`, where `CMT` is the compartment name.  You should write a differential 
##'   equation for every compartment (even if it is only `dxdt_CMT = 0;`).  Notice that we 
##'   make reference to data items like `GUT` (the amount in the `GUT` compartment) and `KA` (the
##'   absorption rate constant) that we specified in `$PARAM`.
##'   1.  <font id="alert">`$TABLE`</font> allows you to include derived quantities in the simulated output.  Use the `table`
##'   macro.  Note: do not table compartment quantities (like `CENT`).  These will show up in 
##'   simulated output by default.  `$TABLE` must also be syntactically correct `C++` code.
##'   1. <font id="dsbb">`$CAPTURE`</font> allows shorthand way to table several model variables.
##'   
##'   <font id="alert">NOTE:</font> Code blocks in <font color="firebrick">red</font> are blocks containing `C++` code; every
##'   line in these blocks should end with `;`.
##'   

##' # Basic interaction with model and output
##' 
##' ## Check names and values for parameters and initial conditions
##' 
param(mod)
#+
init(mod)

##' ## Change the value of a parameter
##' 
##' Note: this section illustrates basic interaction with the model object to update
##' the value of a parameter.  Sometimes persistent changes in the parameter values
##' are desired.  However, a more efficient way to simulate under a large number 
##' of parameter values is to pass parameters in via an input data set.  See below.
##' 
mod <- param(mod, CL=2.2)


##' This permanently changes the value of `CL` in `mod`.  To update on the fly:
out <- mod %>%
  param(CL=1.8) %>% 
  mrgsim()
##'

##' Check the value of `CL` in `out`
param(out)

##' Update a parameter used to define an initial condition
mod %>% init
mod %>% param(KOUT=5) %>% init


##' ## Change the simulation times
##' 
##' To simulate from time 0 to 72 with a simulated value every 3 time units as 
##' well as times 0.25, 0.5, 1, and 2:
##'
##' 

out <- mod %>%
  init(GUT=100) %>%
  update(end=72, delta=3, add=c(0.25, 0.5, 1, 2)) %>%
  mrgsim 

range(out$time)

head(out, n=8)

##' ## Request certain outputs
##' 
##' By default, all compartments and tabled items will show up in the simulated
##' output.  `mrgsolve` also lets you customize output from the `R` side.  
##' You can request certain compartments or derived variables to show 
##' up in the output (and preventing other compartments or derived
##' variables from showing up).
##' 
##' Use `Req` to request only `CP` and `RESP`
##' 
out <- mod %>% 
  init(GUT=100) %>%
  Req(CP,RESP) %>%
  mrgsim
#+
out

##' 
##' `ID` and `time` will show up regardless of what was requested.
##' 
##' 

##' ## Coerce output to different `R` objects
out <- mod %>% init(GUT=100) %>% mrgsim %>% limit(time <=2)

#+
as.data.frame(out)
#+
as.matrix(out)
#+
dplyr::as.tbl(out)



##' # Implement PK dosing events or other interventions into the simulation
##' 
##' In the examples above, we already saw how to set the initial condition for a 
##' compartment, thus mimicing a dose at the very start of the simulation.  
##' 
##' In this section, we'll see how to use event objects and input data sets.
##' 
##' 
##' 
##' Available interventions and corresponding `evid`:
##' 
##'   * Bolus dosing (`evid` 1, with `rate`==0)
##'   * Zero order infusion (`evid` 1, with `rate` > 0)
##'   * Other type event (`evid` 2)
##'   * Compartment reset (`evid` 3)
##'   * Reset and dose (`evid` 4)
##'   * Replace the amount in a specific compartment (`evid` 8)
##' 
##' 
##' ## Implement an intervention via events object
##' 
##' 
##' An events object is a quick an easy way to look at an intervention or set of interventions 
##' in a model.
mod %>%
  ev(amt=1000, ii=24, rate=200, addl=9, cmt=2) %>%
  mrgsim(end=360, delta=0.1) %>%
  plot(CP~.)


##' 
##' Create some event objects using the `ev` function
load <- ev(amt=1000)
maint <- ev(time=6,amt=200, ii=12, addl=100)

#+
load 
maint

##' This looks like a mini data set with no observation records.  When we simulate 
##' with this events object, the dosing events are implemented and observations are 
##' filled in by the grid of observation times set in the model object.
##' 
##' 
##' Combine event objects with `+` operator
load + maint

##' or use the `%then%` operator to have one set of events start when another 
##' set finishes.
per1 <- ev(time=12,amt=600, ii=24, addl=9) 
per2 <- ev(amt=300, ii=12, addl=19)
#+#
per1 %then% per2


cross <- per1 %then% per2 %then% ev(amt=5000,rate=50)
#+
cross
##' To simulate with an events object, pass in via `ev`
out <- mod %>% ev(cross) %>% mrgsim(end=700)
#+
plot(out, RESP+CP~.)

##' ## Implement events via data set
##' 
##' See `?exdatasets` help topic for example data sets and `?data_set` for data set requirements.
##' 
##' First, load a data set that has no observation records
##' 
data(extran1)
#+
extran1

##' There are 5 subjects with bolus or infusion doses, but no observation records.
##' 
##' We pass this data set into the problem with the `data_set` function
##' 
out <- mod %>% data_set(extran1) %>% mrgsim(end=240)

#+
plot(out, CP+RESP~time|factor(ID))

##' `mrgsolve` simulates each subject with the time grid found
##' in the model object
mod

##' The current simulation times can be checked with `stime`
stime(mod)

##' Now, load a data set with events and observations
data(exTheoph)

#+
head(exTheoph)

##' When we simulate from this data set, all dosing events and observations
##' will come from the data set.

out <- mod %>% data_set(exTheoph) %>% mrgsim

#+
plot(out, CP~time|factor(ID), type='b')

##' See the `obsaug` argument to `mrgsim` to pad 
##' the output with extra observations when simulating from
##' a data set that includes `evid` 0 and `evid` 1 records.
##' 
##' 
##' ## Request only observation records in simulated output
##' 
##' See also `?mrgsim`
out
#+
mod %>% data_set(exTheoph) %>% carry.out(evid) %>% obsonly %>% mrgsim 


##' # Quick sensitivity analysis
mod <- mrgsolve:::house()

##' Use the `knobs` function
#+
out <- mod %>% 
  update(end=630,delta=0.1) %>% 
  knobs(VC=c(10,30,100),amt=1000,ii=12, addl=100, cmt=2)

#+ fig.height=4, fig.width=8
plot(out,CP~., auto.key=list(columns=3))


##' # Manipulate the value of parameters in the simulation
##' 
##' In an earlier section, we saw how to manipulate the parameter 
##' list through the `param` function.  A more efficient way 
##' of doing this for several parameters is by attaching parameters 
##' to a data set.  This is a similar concept to doing two-stage PK/PD 
##' analysis where a PK model is fit and the post-hoc PK parameter
##' estimates are added to the data set to simulate PK when fitting 
##' the PD data.  `mrgsolve` does not optimize anything, but the concept 
##' is similar.  
##' 
##' Parameters may be attached to `data` data sets or `idata` data sets.
##' 
##' 
##' ## Passing individual level parameters into the problem
##' 
##' See help topic `?exdatasets` for example data sets.
##' 
##' `idata` is a data set of individual-level data.  The data set is one `ID` per row and 
##' must include an `ID` column with unique `ID`s.
##' 
##' Load an example `idata` data set
data(exidata)
#+
exidata
##' Notice the required `ID` column.  Also, notice that 
##' `CL`, `VC`, and `KA` are columns in the data set.  These names also
##' appear in `$PARAM`.  When `mrgsolve` starts to simulate each `ID` in `exidata`,
##' `CL`, `VC` and `KA` will get updated to that value in `exidata`.
##' 
##' 
##' Pass the data set in with the `idata_set` function

out <- mod %>% idata_set(exidata) %>% init(GUT=100) %>% mrgsim(end=72)

##' All 10 subjects in `exidata` show up in the simulation
plot(out)

##' If we pass in the events object with and `idata` data set, those events
##' are implemented in every `ID` in `idata`
out <- mod %>% idata_set(exidata) %>% ev(amt=100,ii=24, addl=5) %>% mrgsim(end=240)

#+
plot(out, CP+RESP~.)



##' ## Pass in parameters on the data set
##' 
##' Here is a full data set with parameters attached
data(extran3)
#+
head(extran3)
##' It is certainly possible to take the approach to simulate and it may be 
##' necessary to implement your desired simulation.
mod %>% data_set(extran3) %>% mrgsim %>% plot
##' However, note that we developed `idata` data sets and data sets without 
##' the need to include observation records to ease the data assembly burden 
##' in case your simulation can be accommodated using the convenience features.
##' 


##' ## Parameter update hierarchy
##' 
##' So far, we have a bunch of ways to get parameters into the problem:
##' 
##'   1. Through parameter declaration in `$PARAM` and the default value assigned there
##'   1. Through `idata` data sets
##'   1. Through the `data` data set
##' 
##' This is the order that `mrgsolve` implements the parameter updates: the default
##' value assigned in `$PARAM` is in effect until the parameter is updated through the data sets. 
##' `idata` updates are implemented and will overide the default value from `$PARAM` at the 
##' start of each `ID` in the simulation.  Then, parameters that are attached to 
##' the `data`set will get updated as `mrgsolve` integrates from record to record 
##' through the data set.  So, parameters specified in the `data`set get the final 
##' say over other updates or initial declaration.  Also, note that it is not necessary to update 
##' at all if a parameter applies to all `ID`s at all times.
##' 

##' 
##' ## Copy input data set columns into simulated output
##' 
##' Let's simulate with `exidata` and tell `mrgsolve` to copy 
##' the `FOO` column into the simulated output 

##' Use the `carry.out` function and name data set items to include
##' in simulated output.  Note that `amt`, `rate`, `cmt`, `ii`, `addl`, `ss` are 
##' always available for `carry.out`, regardless of whether or not they appear
##' in the data set.
#+
out <- mod %>% 
  carry.out(evid,amt,FOO) %>%
  idata_set(exidata) %>% 
  ev(amt=300, ii=12, addl=9) %>%
  mrgsim(end=120, Req="RESP,CP")

#+
out
#+
plot(out, CP~time|factor(FOO), scales="same")

##' Here is one way to do sensitivity analysis on `CL` and `VC`

idata <- expand.idata(CL=seq(0.5,2,0.5), VC=seq(10,50,10))

#+
mod %>% idata_set(idata) %>% 
  ev(amt=300, ii=24, addl=9) %>% 
  carry.out(CL,VC) %>%
  mrgsim(end=120) %>% 
  plot(.,CP~time|factor(VC), groups=CL,scales="same")


##' 
##' # Do simulations with more complexity
##' 
##' ## Simulate from a data set
##' 
##' There are many ways to create a data frame of interventions to guide simulation
##' from `mrgsolve`.  A quick way to do it is with `expand.ev`.  
##' 
data <- expand.ev(amt=c(100,300,500), rate=60, ii=24, addl=2)
#+
data
##'This will allow simulation of 100, 300 and 500 mg infusions over 1 hour
##'every 24 hours x 3 doses.  
##'
##' Pass this data frame to the simulation with `data_set`
##' 

out <- mod %>%
  data_set(data) %>% Req(CP,RESP) %>%
  update(end=96, delta=0.1) %>%
  mrgsim
#+ fig.height=4
plot(out)

##' ## Do population simulation
##' 
pop <- '
$PARAM  KA = 0.5, TVCL = 1, TVVC = 30, WT=70
$CMT GUT CENT
$SET end=36, delta=0.5

$MAIN
double CLi = exp(log(TVCL) + 0.75*log(WT/70) + ECL);
double VCi = exp(log(TVVC) +      log(WT/70) + EVC);

$ODE
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CLi/VCi)*CENT;

$OMEGA 0 0
labels=s(ECL,EVC)

$SIGMA 0
labels=s(RUV)

$TABLE
table(IPRED) = CENT/VCi;
table(DV) = table(IPRED)*exp(RUV);

$CAPTURE CLi VCi ECL
'

#+ message=FALSE
mod <- mread("popExample",tempdir(),pop)

#+
see(mod)

##' ETAs are 0 because we haven't set $OMEGA yet
mod %>% ev(amt=100) %>% mrgsim

##' Add a correlation matrix to the model object.  The matrix
##' must be 2x2 (as we coded in the control stream) or an error will result.
out <- mod %>% ev(amt=100) %>% omat(cmat(0.1, 0.7,0.3)) %>% mrgsim(nid=12)
#+
plot(out)

##' `cmat` gave us a correlation of 0.7 between $\eta_{CL}$ and $\eta_{VC}$
omat(out)
#+
cov2cor(as.matrix(omat(out)))

##' Make the change persistent
omat(mod)
mod <- mod %>% omat(cmat(0.1, 0.7, 0.3))
omat(mod)


##' ## Do sensitivity analysis
##' 
##' Since `WT` is a "parameter", we can do sensitivity analysis using `knobs`
##' 

##' First, drop `$OMEGA` and `$SIGMA` from the model.  This can't be undone 
##' without recompiling the model
mod <- mod %>% drop.re()
#+
revar(mod)

##' Knobs creates a series of runs consisting of all combinations of parameters that
##' were passed to knobs.  
out <- mod %>% 
  ev(amt=300, ii=12, addl=19) %>%
  knobs(WT=seq(40,140,10), TVVC=seq(10,40,10),TVCL=c(0.9,1,1.25), end=240)

#+
limit(out, WT==70)

##' Changes in trough concentration at day 10 with weight, `TVCL`, and `TVVC`
#+ fig.height=4.5, fig.width=10
out %>% as.tbl %>% filter(time==240) %>%
  ggplot(data=., aes(x=WT, y=IPRED, col=factor(TVVC))) + 
  geom_point() + geom_line() + facet_grid(~TVCL) +
  scale_x_continuous(breaks=unique(out$WT)) + xlab("Cmin")



##' # Session Info
sessionInfo()
date()

##' <hr>
##' <center>&copy; 2016 Metrum Research Group, LLC<br><a href="http://www.metrumrg.com">www.metrumrg.com</a></center>






