##' ---
##' author: "Metrum Research Group, LLC"
##' date: ""
##' title: "Set initial conditions"
##' output: 
##'   md_document:
##'     variant: markdown_github
##' 
##' ---
##' 

#+ echo=FALSE
library(knitr)
opts_chunk$set(comment='.',fig.path="img/init-")


#+
library(mrgsolve)


##' # Summary
##' 
##' * `mrgsolve` keeps a base list of compartments and initial conditions that you can update __either__ from `R` or from inside the model specification
##'     * When you use `$CMT`, the value in that base list is assumed to be 0 for every compartment
##'     * `mrgsolve` will by default use the values in that base list when starting the problem
##'     * When only the base list is available, every individual will get the same initial condition
##' * You can __override__ this base list by including code in `$MAIN` to set the initial condition
##'     * Most often, you do this so that the initial is calculated as a function of a parameter
##'     * For example, `$MAIN RESP_0 = KIN/KOUT;` when `KIN` and `KOUT` have some value in `$PARAM`
##'     * This code in `$MAIN` overwrites the value in the base list for the current `ID`
##' * For typical PK/PD type models, we most frequently initialize in `$MAIN`
##'     * This is equivalent to what you might do in your NONMEM model
##' * For larger systems models, we often just set the initial value via the base list
##'         
##' 


##' # Make a model only to examine `init` behavior
##' 
##' Note: `IFLAG` is my invention only for this demo.  The demo
##' is always responsible for setting and interpreting the value (it is not 
##' reserved in any way and `mrgsolve` does not control the value).
##' 
##' For this demo
##' 
##' * Compartment `A` initial condition defaults to 0
##' * Compartment `A` initial condition will get set to `BASE` __only__ if `IFLAG  > 0`
##' * Compartment `A` always stays at the initial condition
##' 
code <- '
$PARAM BASE=100, IFLAG = 0

$CMT A

$MAIN

if(IFLAG > 0) A_0 = BASE;

$ODE dxdt_A = 0;
'

#+ message=FALSE
mod <- mread("init",tempdir(),code)

##' 
##' __Check the initial condition__
#+
init(mod)

##' 
##' Note:
##' 
##' * We used `$CMT` in the model spec; that implies that the base initial condition for `A` is set to 0
##' * In this chunk, the code in `$MAIN` doesn't get run because `IFLAG` is 0
##' * So, if we don't update something in `$MAIN` the initial condition is as we set it in the base list
##' 
mod %>% mrgsim %>% plot



##' __Next, we update the base initial condition for `A` to 50__
##' 
##' Note:
##' 
##' * The code in `$MAIN` still doesn't get run because `IFLAG` is 0
##' 
mod %>% init(A = 50) %>% mrgsim %>% plot
##' 



##' 
##' __Now, turn on `IFLAG`__
##'
##' Note:
##' 
##' * Now, that code in `$MAIN` gets run
##' * `A_0` is set to the value of `BASE`
##' 
##'
mod %>% param(IFLAG=1) %>% mrgsim %>% plot

#+
mod %>% param(IFLAG=1, BASE=300) %>% mrgsim %>% plot

##' 
##' # Example PK/PD model with initial condition
##' 
##' Just to be clear, there is no need to set any sort of flag to set the initial condition.
##' 
##' 

code <- '
$PARAM AUC=0, AUC50 = 75, KIN=200, KOUT=5

$CMT RESP

$MAIN 
RESP_0 = KIN/KOUT;

$ODE

dxdt_RESP = KIN*(1-AUC/(AUC50+AUC)) - KOUT*RESP;

'



#+ message=FALSE
mod <- mread("init2", tempdir(), code)

##' 
##' The initial condition is set to 40 per the values of `KIN` and `KOUT`
#+
mod %>% mrgsim %>% plot

##' Even when we change `RESP_0` in `R`, the calculation in `$MAIN` gets the final say
mod %>% init(RESP=1E9) %>% mrgsim


##' # Remember: calling `init` will let you check to see what is going on
##' 
##' * It's a good idea to get in the habit of doing this when things aren't clear
##' * `init`  first takes the base initial condition list, then calls `$MAIN` and does any calculation 
##' you have in there; so the result is the calculated initials
##' 
init(mod)

mod %>% param(KIN=100) %>% init

##' # Extra bonus
##' 
##' Set initial conditions via `idata`
##' 

##' 
##' Go back to house model
##' 
mod <- mrgsolve:::house()

#+
init(mod)

##' Notes
##' 
##' * In `idata` (only), include a column with `CMT_0` (like you'd 
##' do in `$MAIN`).
##' * When each ID is simulated, the `idata` value will override the 
##' base initial list for that subject.  
##' * But note that if 
##' `CMT_0` is set in `$MAIN`, that will override the `idata` update. 
##' 
idata <- expand.idata(CENT_0 = seq(0,25,1))
#+
idata %>% head

out <- 
  mod %>% 
  idata_set(idata) %>% 
  mrgsim(end=40)

#+
plot(out, CENT~.)


##' # `sessionInfo`
sessionInfo()



