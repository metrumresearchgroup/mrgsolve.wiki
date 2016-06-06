``` r
library(mrgsolve)
```

What are plugins?
=================

Plugins are a way to compile additional, advanced functionality into your `mrgsolve` model. Plugins in `mrgsolve` are patterned after [plugins as implemented in Rcpp](https://github.com/RcppCore/Rcpp/blob/82d8a3a922fc158f2403b233b2ac6861c538d514/man/pluginsAttribute.Rd). The plugin implementation will

-   link your model to `Rcpp` or `RcppArmadillo`, `BH` or `mrgsolve` when compiling
-   include appropriate header files providing new functions to call
-   load other plugins that are dependencies for the plugin you want to use

What plugins are available?
===========================

-   `simeta` to re-simulate `ETA` in `$MAIN`
-   `mrgx` to simulate random variables from different statistical distributions
-   `Rcpp` to link to `Rcpp`
-   `RcppArmadillo` to link to `RcppArmadillo`
-   `BH` to link to `BH`

How do I implement a plugin?
============================

Simply include a `$PLUGIN` block in the model specification file and list the plugin that you want to use. The main plugins right now are `simeta` and `mrgx`. Using simply the `Rcpp` plugin would allow you to write your own Rcpp code in the model specification. Using simply `BH` would allow you to use functions provided by `boost`. But in these cases, you would have to do that programming yourself.

When using `simeta`or `mrgx`, the new functions provided by those plugins are all located in a `mrgx` namespace. Therefore, in order to utilize those functions, you will have to properly reference those functions. For example: `mrgx` provides a simple version of `rnorm`, where a single variate is returned when you specify the mean and standard deviation. Because this function is in the `mrgx` namespace, the call is: `double v = mrgx::rnorm(5,2);`. This version of `rnorm` returns `double`. But note that the user is free to call `Rcpp::NumericVector V = Rcpp::rnorm(100,5,2);` to draw 100 variates from the same distribution.

Examples
========

`simeta`
========

Here is a simple example where `simeta` is used to constrain the baseline values in an indirect response model.

``` r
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
```

``` r
mod <- mcode("simeta", code)
```

``` r
out <- mod %>% ev(amt=100) %>% mrgsim(nid=100, end=72)
```

``` r
out %>% as.tbl %>% distinct(ID) %>% summary
```

    .        ID              time        RESP             KOUT       
    .  Min.   :  1.00   Min.   :0   Min.   : 2.237   Min.   : 2.026  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:14.758   1st Qu.: 2.730  
    .  Median : 50.50   Median :0   Median :27.768   Median : 3.601  
    .  Mean   : 50.50   Mean   :0   Mean   :26.128   Mean   : 6.329  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.:36.624   3rd Qu.: 6.780  
    .  Max.   :100.00   Max.   :0   Max.   :49.370   Max.   :44.706  
    .      KOUTT        
    .  Min.   : 0.1302  
    .  1st Qu.: 1.1839  
    .  Median : 2.0788  
    .  Mean   : 3.4245  
    .  3rd Qu.: 3.6704  
    .  Max.   :29.8667

Distributions
-------------

Here are some examples of some distributions that are available via `mrgx`

``` r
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
```

``` r
mod <- mcode("dist", code, warn=FALSE)
```

``` r
out <- mod %>% mrgsim(end=-1, nid=100000)
```

``` r
summary(out)
```

    .        ID              time        beta           binomial     
    .  Min.   :     1   Min.   :0   Min.   :0.0000   Min.   :0.0000  
    .  1st Qu.: 25001   1st Qu.:0   1st Qu.:0.2774   1st Qu.:0.0000  
    .  Median : 50000   Median :0   Median :0.7469   Median :1.0000  
    .  Mean   : 50000   Mean   :0   Mean   :0.6243   Mean   :0.6708  
    .  3rd Qu.: 75000   3rd Qu.:0   3rd Qu.:0.9723   3rd Qu.:1.0000  
    .  Max.   :100000   Max.   :0   Max.   :1.0000   Max.   :1.0000  
    .   exponential            normal          uniform          weibull        
    .  Min.   : 0.000001   Min.   : 86.24   Min.   :  2.00   Min.   : 0.00005  
    .  1st Qu.: 0.288518   1st Qu.: 97.97   1st Qu.: 51.37   1st Qu.: 1.42738  
    .  Median : 0.698874   Median : 99.98   Median :100.82   Median : 3.48520  
    .  Mean   : 1.004431   Mean   : 99.99   Mean   :100.95   Mean   : 5.01864  
    .  3rd Qu.: 1.397046   3rd Qu.:102.03   3rd Qu.:150.36   3rd Qu.: 6.98920  
    .  Max.   :12.914873   Max.   :112.86   Max.   :200.00   Max.   :62.85797

``` r
data <- 
  out %>% 
  as.tbl %>% 
  distinct(ID) %>%
  gather(variable,value,beta:weibull)
```

``` r
ggplot(data, aes(value)) + 
  geom_histogram() + 
  facet_wrap(~variable, scales="free")
```

![](img/plugins-unnamed-chunk-12-1.png)
