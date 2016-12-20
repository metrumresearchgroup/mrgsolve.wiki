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
##' * `Rcpp` to link to `Rcpp`
##'     - This also makes the [`R` namespace](http://dirk.eddelbuettel.com/code/rcpp/html/namespaceR.html) available for simulating single variates 
##'     from different statistical distributions (see below)
##' * `RcppArmadillo` to link to `RcppArmadillo`
##' * `BH` to link to `BH`
##' 
##' 
##' # How do I implement a plugin?
##' 
##' Simply include a `$PLUGIN` block in the model specification
##' file and list the plugin that you want to use.  The main plugins
##' right now are  `Rcpp` and `BH`.  Using simply the `Rcpp` plugin
##' would allow you to write your own `Rcpp` code in the model specification.  Using 
##' simply `BH` would allow you to use functions provided by `boost`.  But in these
##' cases, you would have to do that programming yourself.
##' 
##' 


##' # Examples
##' 
##' 
##' ## Distributions
##' 
##' After linking to `Rcpp`, you can access any `d/q/p/r` function in the `R` 
##' namespace like this.  More about the `R` namespace in `Rcpp` here: 
##' http://dirk.eddelbuettel.com/code/rcpp/html/namespaceR.html
##' 
##' The model code looks like this:
##' 


code <- '
$PARAM mu = 100, sd = 3, lambda = 1, A = 2, B = 200
p = 0.67, Rate = 1, shape = 1, scale = 5
shape1 = 0.5, shape2 = 0.3

$PLUGIN Rcpp

$MAIN
double normal      = R::rnorm(mu,sd);
double beta        = R::rbeta(shape1,shape2);
double weibull     = R::rweibull(shape,scale);
double uniform     = R::runif(A,B);
double exponential = R::rexp(Rate);
double binomial    = R::rbinom(1,p);


$CAPTURE
normal beta  weibull uniform exponential binomial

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
  distinct(ID,.keep_all=TRUE) %>%
  gather(variable,value,beta:weibull)

#+ message=FALSE
ggplot(data, aes(value)) + 
  geom_histogram() + 
  facet_wrap(~variable, scales="free")

