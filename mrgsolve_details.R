##' ---
##' title: ""
##' date: ""
##' author: ""
##' output: 
##'   md_document: 
##'     variant: markdown_github
##' ---
##' 

##' 
#+ message=FALSE
library(mrgsolve)
library(dplyr)
library(rbenchmark)
knitr::opts_chunk$set(comment='.')

##' # `mread_cache`
##' 
##' Try caching the model
##' 
mod <- mread_cache("irm1", modlib(), soloc='.', preclean=TRUE)

##' Now read again
mod <- mread_cache("irm1", modlib(), soloc='.')


##' 
##' # `loadso`
##'
##' You can always load the model shared object on a worker
##' 

mod <- mread_cache("irm1", modlib(), soloc='.')

#+
mrgsolve:::funset(mod)
#+
mrgsolve:::pointers(mod)
#+
dyn.unload(mrgsolve:::sodll(mod))

##' I need to fix this
#+
mrgsolve:::funset(mod)

#+
loadso(mod)

#+
mrgsolve:::funset(mod)


##' 
##' # `readRDS` alternative
##' 
##' Better than alternative ... maybe not perfect but should 
##' work with parallel better
##' 


x <- sample(1:100)

print(x[3])

saveRDS(file="x.RDS",x)

code <- '

$PLUGIN Rcpp mrgx

$ENV
stopifnot(file.exists("x.RDS"))
x <- readRDS("x.RDS")

$GLOBAL
Rcpp::NumericVector x;
Rcpp::Function print("print");

$PREAMBLE
x = mrgx::get<Rcpp::NumericVector>("x", self);
print(x[2]);

'

##' You need to set `project` here ... `readRDS` gets called 
##' from the `project` directory:
mod <- mcode_cache("readRDS", code, project='.')

mod %>% mrgsim


##' 
##' # `qsim`
##' 
##' A little quicker (maybe ... ?) and simpler
##' simulation routine. Esp if you don't have ID-specific 
##' dosing events to tease apart.  But really problem 
##' dependent ... YMMV.
##' 

#+
mod <- mread_cache("irm1", modlib(),soloc=".")

#+
e <- ev(amt=1000,ii=24,addl=9)
#+
times <- tgrid(0,240,2)

##' Do this once, outside of the main sim call
#+
recm <- recmatrix(e,times)

##' ## Benchmark
#+
benchmark(a <- qsim(mod,recm), replications=1000,
          b <- mrgsim(mod, events=e, tgrid=times))[,c(1,2,3,4)]


