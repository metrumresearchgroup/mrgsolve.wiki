##' ---
##' output:
##'   md_document:
##'     variant: markdown_github
##' ---

#+ message=FALSE
library(mrgsolve)
#+ echo=FALSE, message=FALSE
library(ggplot2)
library(tidyr)
library(dplyr)
library(knitr)
opts_chunk$set(comment='.', fig.path="img/plugins-")


##' # What are plugins?
##' 
##' Plugins are a way to compile additional, advanced functionality 
##' into your `mrgsolve` model.  Plugins in `mrgsolve` are patterned after 
##' [plugins as implemented in Rcpp](https://github.com/RcppCore/Rcpp/blob/82d8a3a922fc158f2403b233b2ac6861c538d514/man/pluginsAttribute.Rd).
##' The plugin implementation will 
##' 
##' - link your model to `Rcpp` or `RcppArmadillo`, `BH` or `mrgsolve` when 
##' compiling
##' - include appropriate header files providing new functions to call  
##' - load other plugins that are dependencies for the plugin you want to use
##' 
##' 
##' 
##' 
##' # What plugins are available?
##' 
##' * `simeta` to re-simulate `ETA` in `$MAIN`
##' * `mrgx` to simulate random variables from different statistical distributions
##' * `Rcpp` to link to `Rcpp`
##' * `RcppArmadillo` to link to `RcppArmadillo`
##' * `BH` to link to `BH`
##' 
##' 
##' # How do I implement a plugin?
##' 
##' Simply include a `$PLUGIN` block in the model specification
##' file and list the plugin that you want to use.  The main plugins
##' right now are `simeta` and `mrgx`.  Using simply the `Rcpp` plugin
##' would allow you to write your own Rcpp code in the model specification.  Using 
##' simply `BH` would allow you to use functions provided by `boost`.  But in these
##' cases, you would have to do that programming yourself.
##' 
##' When using `simeta`or `mrgx`, the new functions provided by 
##' those plugins are all located in a `mrgx` namespace.  Therefore,
##' in order to utilize those functions, you will have to properly 
##' reference those functions.  For example: `mrgx` provides a 
##' simple version of `rnorm`, where a single variate is returned
##' when you specify the mean and standard deviation.  Because 
##' this function is in the `mrgx` namespace, the call is:
##' `double v = mrgx::rnorm(5,2);`.  This version of `rnorm` 
##' returns `double`.  But note that the user is free to
##' call `Rcpp::NumericVector V = Rcpp::rnorm(100,5,2);` 
##' to draw 100 variates from the same distribution.  
##' 


##' # Examples
##' 
##' # `simeta`
##' 
##' Here is a simple example where `simeta` is used
##' to constrain the baseline values in an 
##' indirect response model. 
##' 

code <- '
$PARAM AUC = 0, AUC50 = 97
KIN = 100, TVKOUT = 2

$CMT RESP

$OMEGA labels=s(EKOUT,EKOUTT)
1 1

$PLUGIN simeta

$MAIN

double KOUT = TVKOUT*exp(EKOUT);

double KOUTT = TVKOUT*exp(EKOUTT);


if(NEWIND <= 1) {
  RESP_0 = KIN/KOUT;
  int i = 0;
  while(RESP_0 > 50 && i < 100) {
    mrgx::simeta(_omega,_eta);
    KOUT = TVKOUT*exp(EKOUT);  
    RESP_0 = KIN/KOUT;
    i++;
  }
  RESP_0 = KIN/KOUT;
}

$ODE

dxdt_RESP = KIN*(AUC/(AUC50+AUC)) - KOUT*RESP;

$CAPTURE KOUT KOUTT
'

#+ message=FALSE
mod <- mcode("simeta", code)
#+ message=FALSE
out <- mod %>% ev(amt=100) %>% mrgsim(nid=100, end=72)
#+ message=FALSE
out %>% as.tbl %>% distinct(ID) %>% summary


##' ## Distributions
##' 
##' Here are some examples of some distributions that are available 
##' via `mrgx`
##' 
##' 
##' 


code <- '
$PARAM mu = 100, sd = 3, lambda = 1, A = 2, B = 200
p = 0.67, Rate = 1, shape = 1, scale = 5
shape1 = 0.5, shape2 = 0.3

$PLUGIN mrgx

$MAIN
double normal      = mrgx::rnorm(mu,sd);
double beta        = mrgx::rbeta(shape1,shape2);
double weibull     = mrgx::rweibull(shape,scale);
double uniform     = mrgx::runif(A,B);
double exponential = mrgx::rexp(Rate);
double binomial    = mrgx::rbinom(p);

$CAPTURE
normal beta weibull uniform exponential binomial

'
#+ message=FALSE
mod <- mcode("dist", code, warn=FALSE)

#+
out <- mod %>% mrgsim(end=-1, nid=100000)

#+
summary(out)

#'

data <- 
  out %>% 
  as.tbl %>% 
  distinct(ID) %>%
  gather(variable,value,beta:weibull)

#+ message=FALSE
ggplot(data, aes(value)) + 
  geom_histogram() + 
  facet_wrap(~variable, scales="free")


