##' ---
##' output: 
##'   md_document:
##'     variant: markdown_github
##' ---

##'
##' # `Rcpp::Environment`
##' 
##' - We use `$ENV` to define some `R` objects
##' - We can access those objects via an environment passed into the problem
##' - We can also access `.GlobalEnv` or any other function in `R`
##' 
##' This is a bit of a contrived example, but we do have a 
##' use case for stuff like this.
##' 
##' 


#+ message=FALSE
library(mrgsolve)

#+
msg <- function(...) print(paste(unlist(list(...)),collapse=" "))

#+
code <- '
$PARAM CL =1 , V=40

$PLUGIN mrgx

$ENV
interval <- c(-2,2)

f <- function(x) cos(x) - x

$MAIN
Rcpp::Environment env = mrgx::get_envir(self);

Rcpp::Environment stats("package:stats");

Rcpp::Function uniroot = stats["uniroot"];
Rcpp::Function f = env["f"];

Rcpp::NumericVector interval = env["interval"];

Rcpp::List ans = uniroot(f,interval);

capture y = Rcpp::as<double>(ans["root"]);

Rcpp::Environment global = Rcpp::Environment::global_env();
Rcpp::Function msg = global["msg"];

if(TIME > 5) msg("Time is", TIME);

if(TIME==10) {
  msg("Done!");
}

$PKMODEL ncmt=1
$CMT CENT
'

#+
mod <- mcode("foo", code)

#+
mod %>% ev(amt=100) %>% mrgsim(end=10)
#+
stats::uniroot(function(x) {cos(x)-x}, c(-2,2))$root




