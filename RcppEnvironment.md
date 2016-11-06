`Rcpp::Environment`
===================

-   We use `$ENV` to define some `R` objects
-   We can access those objects via an environment passed into the problem
-   We can also access `.GlobalEnv` or any other function in `R`

This is a bit of a contrived example, but believe it or not, we do have a model in production that uses stuff like this. There will be a performance ding for calling `R` functions here, so for the actual model, we used `boost::math::tools::toms748_solve` via `$PLUGIN BH`. Other places where we might have used an `R` function, we just re-coded our own in `Rcpp`. For example, we re-coded `stats::approx` in `Rcpp` and passed in interpolation coordinates
via `Rcpp::Environment`.

``` r
library(mrgsolve)
```

``` r
msg <- function(...) print(paste(unlist(list(...)),collapse=" "))
```

``` r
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

capture root = Rcpp::as<double>(ans["root"]);

Rcpp::Environment global = Rcpp::Environment::global_env();
Rcpp::Function msg = global["msg"];

if(TIME > 5) msg("Time is", TIME);

if(TIME==10) {
  msg("Done!");
  msg("The root is", root);
}

$PKMODEL ncmt=1
$CMT CENT
'
```

``` r
mod <- mcode("foo", code)
```

    ## Compiling foo ...

    ## done.

``` r
mod %>% ev(amt=100) %>% mrgsim(end=10)
```

    ## [1] "Time is 6"
    ## [1] "Time is 7"
    ## [1] "Time is 8"
    ## [1] "Time is 9"
    ## [1] "Time is 10"
    ## [1] "Done!"
    ## [1] "The root is 0.739085186511972"

    ## Model:  foo.cpp 
    ## Dim:    12 x 4 
    ## Time:   0 to 10 
    ## ID:     1 
    ##      ID time   CENT   root
    ## [1,]  1    0   0.00 0.7391
    ## [2,]  1    0 100.00 0.7391
    ## [3,]  1    1  97.53 0.7391
    ## [4,]  1    2  95.12 0.7391
    ## [5,]  1    3  92.77 0.7391
    ## [6,]  1    4  90.48 0.7391
    ## [7,]  1    5  88.25 0.7391
    ## [8,]  1    6  86.07 0.7391

``` r
stats::uniroot(function(x) {cos(x)-x}, c(-2,2))$root
```

    ## [1] 0.7390852
