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

-   `Rcpp` to link to `Rcpp`
    -   This also makes the [`R` namespace](http://dirk.eddelbuettel.com/code/rcpp/html/namespaceR.html) available for simulating single variates from different statistical distributions (see below)
-   `RcppArmadillo` to link to `RcppArmadillo`
-   `BH` to link to `BH`

How do I implement a plugin?
============================

Simply include a `$PLUGIN` block in the model specification file and list the plugin that you want to use. The main plugins right now are `Rcpp` and `BH`. Using simply the `Rcpp` plugin would allow you to write your own `Rcpp` code in the model specification. Using simply `BH` would allow you to use functions provided by `boost`. But in these cases, you would have to do that programming yourself.

Examples
========

Distributions
-------------

After linking to `Rcpp`, you can access any `d/q/p/r` function in the `R` namespace like this. More about the `R` namespace in `Rcpp` here: <http://dirk.eddelbuettel.com/code/rcpp/html/namespaceR.html>

The model code looks like this:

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
normal beta  weibull uniform exponential binomial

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

    .        ID              time       normal            beta       
    .  Min.   :     1   Min.   :0   Min.   : 88.03   Min.   :0.0000  
    .  1st Qu.: 25001   1st Qu.:0   1st Qu.: 97.95   1st Qu.:0.2778  
    .  Median : 50000   Median :0   Median :100.00   Median :0.7493  
    .  Mean   : 50000   Mean   :0   Mean   : 99.98   Mean   :0.6253  
    .  3rd Qu.: 75000   3rd Qu.:0   3rd Qu.:101.99   3rd Qu.:0.9731  
    .  Max.   :100000   Max.   :0   Max.   :111.86   Max.   :1.0000  
    .     weibull            uniform        exponential         binomial     
    .  Min.   : 0.00006   Min.   :  2.00   Min.   : 0.0000   Min.   :0.0000  
    .  1st Qu.: 1.42884   1st Qu.: 51.44   1st Qu.: 0.2887   1st Qu.:0.0000  
    .  Median : 3.44508   Median :100.67   Median : 0.6969   Median :1.0000  
    .  Mean   : 4.97476   Mean   :100.88   Mean   : 1.0067   Mean   :0.6692  
    .  3rd Qu.: 6.90774   3rd Qu.:150.60   3rd Qu.: 1.3922   3rd Qu.:1.0000  
    .  Max.   :57.24717   Max.   :200.00   Max.   :11.4863   Max.   :1.0000

``` r
data <- 
  out %>% 
  as.tbl %>% 
  distinct(ID,.keep_all=TRUE) %>%
  gather(variable,value,beta:weibull)
```

``` r
ggplot(data, aes(value)) + 
  geom_histogram() + 
  facet_wrap(~variable, scales="free")
```

![](img/plugins-unnamed-chunk-8-1.png)
