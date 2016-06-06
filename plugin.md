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
    .  Min.   :  1.00   Min.   :0   Min.   : 1.607   Min.   : 2.055  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:16.164   1st Qu.: 2.924  
    .  Median : 50.50   Median :0   Median :23.025   Median : 4.343  
    .  Mean   : 50.50   Mean   :0   Mean   :24.664   Mean   : 6.418  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.:34.199   3rd Qu.: 6.187  
    .  Max.   :100.00   Max.   :0   Max.   :48.669   Max.   :62.226  
    .      KOUTT        
    .  Min.   : 0.1402  
    .  1st Qu.: 1.0736  
    .  Median : 1.9439  
    .  Mean   : 3.7118  
    .  3rd Qu.: 5.0459  
    .  Max.   :34.6151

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
double n = mrgx::rnorm(mu,sd);
double b = mrgx::rbeta(shape1,shape2);
double w = mrgx::rweibull(shape,scale);
double u = mrgx::runif(A,B);
double e = mrgx::rexp(Rate);
double z = mrgx::rbinom(p);

$CAPTURE
n b w u e z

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

    .        ID              time         b                e           
    .  Min.   :     1   Min.   :0   Min.   :0.0000   Min.   : 0.00001  
    .  1st Qu.: 25001   1st Qu.:0   1st Qu.:0.2795   1st Qu.: 0.28567  
    .  Median : 50000   Median :0   Median :0.7449   Median : 0.69094  
    .  Mean   : 50000   Mean   :0   Mean   :0.6244   Mean   : 0.99834  
    .  3rd Qu.: 75000   3rd Qu.:0   3rd Qu.:0.9725   3rd Qu.: 1.38701  
    .  Max.   :100000   Max.   :0   Max.   :1.0000   Max.   :12.26232  
    .        n                u                w                  z       
    .  Min.   : 87.57   Min.   :  2.00   Min.   : 0.00001   Min.   :0.00  
    .  1st Qu.: 97.97   1st Qu.: 51.53   1st Qu.: 1.45233   1st Qu.:0.00  
    .  Median : 99.99   Median :101.51   Median : 3.46270   Median :1.00  
    .  Mean   : 99.99   Mean   :101.25   Mean   : 5.00435   Mean   :0.67  
    .  3rd Qu.:102.01   3rd Qu.:151.05   3rd Qu.: 6.93276   3rd Qu.:1.00  
    .  Max.   :113.35   Max.   :200.00   Max.   :55.87840   Max.   :1.00

``` r
data <- 
  out %>% 
  as.tbl %>% 
  distinct(ID) %>%
  gather(variable,value,b:z)
```

``` r
ggplot(data, aes(value)) + 
  geom_histogram() + 
  facet_wrap(~variable, scales="free")
```

![](img/plugins-unnamed-chunk-12-1.png)
