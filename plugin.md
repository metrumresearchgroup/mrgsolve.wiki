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
-   `Rcpp` to link to `Rcpp`
    -   This also makes the `R` namespace available for simulating single variates from different statistical distributions (see below)
-   `RcppArmadillo` to link to `RcppArmadillo`
-   `BH` to link to `BH`

How do I implement a plugin?
============================

Simply include a `$PLUGIN` block in the model specification file and list the plugin that you want to use. The main plugins right now ar `simeta` and `Rcpp`. Using simply the `Rcpp` plugin would allow you to write your own `Rcpp` code in the model specification. Using simply `BH` would allow you to use functions provided by `boost`. But in these cases, you would have to do that programming yourself.

When using `simeta`, the new functions all located in a `mrgx` namespace. Therefore, in order to utilize those functions, you will have to properly reference those functions.

Examples
========

`simeta`
========

Here is a simple example where `simeta` is used to constrain the baseline values in an indirect response model.

``` r
code <- '
[PARAM]
AUC = 0, AUC50 = 97
KIN = 100, TVKOUT = 2

[CMT] RESP

[OMEGA]
labels=s(EKOUT,EKOUTT)
1 1

[PLUGIN] simeta

[MAIN]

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

[ODE]
dxdt_RESP = KIN*(AUC/(AUC50+AUC)) - KOUT*RESP;

[CAPTURE]
KOUT KOUTT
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
    .  Min.   :  1.00   Min.   :0   Min.   : 1.599   Min.   : 2.021  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:16.311   1st Qu.: 2.586  
    .  Median : 50.50   Median :0   Median :26.256   Median : 3.809  
    .  Mean   : 50.50   Mean   :0   Mean   :26.626   Mean   : 5.949  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.:38.665   3rd Qu.: 6.135  
    .  Max.   :100.00   Max.   :0   Max.   :49.472   Max.   :62.529  
    .      KOUTT       
    .  Min.   : 0.128  
    .  1st Qu.: 0.959  
    .  Median : 1.826  
    .  Mean   : 3.490  
    .  3rd Qu.: 4.443  
    .  Max.   :18.425

Distributions
-------------

After linking to `Rcpp`, you can access any `d/q/p/r` function in the `R` namespace like this:

``` r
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
    .  1st Qu.: 25001   1st Qu.:0   1st Qu.:0.2844   1st Qu.:0.0000  
    .  Median : 50000   Median :0   Median :0.7511   Median :1.0000  
    .  Mean   : 50000   Mean   :0   Mean   :0.6269   Mean   :0.6708  
    .  3rd Qu.: 75000   3rd Qu.:0   3rd Qu.:0.9726   3rd Qu.:1.0000  
    .  Max.   :100000   Max.   :0   Max.   :1.0000   Max.   :1.0000  
    .   exponential            normal          uniform           weibull        
    .  Min.   : 0.000009   Min.   : 85.56   Min.   :  2.003   Min.   : 0.00004  
    .  1st Qu.: 0.288505   1st Qu.: 97.97   1st Qu.: 51.598   1st Qu.: 1.43443  
    .  Median : 0.692264   Median : 99.99   Median :100.675   Median : 3.47145  
    .  Mean   : 1.000344   Mean   : 99.99   Mean   :101.028   Mean   : 4.98954  
    .  3rd Qu.: 1.387116   3rd Qu.:101.99   3rd Qu.:150.577   3rd Qu.: 6.92542  
    .  Max.   :10.615480   Max.   :113.89   Max.   :199.998   Max.   :63.84245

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
