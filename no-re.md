``` r
library(mrgsolve)
```

    ## mrgsolve: Community Edition

    ## www.github.com/metrumresearchgroup/mrgsolve

About
=====

This vignette shows how to take a model with `$OMEGA` and / or `$SIGMA` blocks and simulate without the random effects. This is completely done in `R` with no need to alter or re-compile the model.

A model with $OMEGA
===================

``` r
code <- '
$SET end=72, delta=0.1, request=""

$PARAM TVCL=1, TVVC=30,TVKA=1.2

$CMT GUT CENT

$ADVAN2

$MAIN
pred_CL = TVCL*exp(ETA(1));
pred_VC = TVVC*exp(ETA(2));
pred_KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2 0.72 0.3

$OMEGA
0.5

$TABLE double CP = CENT/pred_VC;
$CAPTURE CP
'
```

``` r
mod <- mread("no_re", tempdir(), code)
```

    . Warning: Invalid blocks found: ADVAN2

Simulate with random effects
============================

``` r
mod %>% ev(amt=1000) %>% mrgsim(nid=20) %>% plot
```

![](img/no-reunnamed-chunk-5-1.png)

Simulate without random effects
===============================

``` r
mod %>% ev(amt=1000) %>% drop.re %>% mrgsim(nid=20) %>% plot
```

![](img/no-reunnamed-chunk-6-1.png)

Here's what is happening
========================

`drop.re`
---------

``` r
mod %>% drop.re %>% revar
```

    . $omega
    . No matrices found
    . 
    . $sigma
    . No matrices found

`$OMEGA` and `$SIGMA` are dropped ... as if you never put them in. The model specification file still holds together because `ETA(n)` default to zero for `ETA(1)` to `ETA(25)`.

With this approach, there is no way to get `$OMEGA` back into the model object. Gone for good.

`zero.re`
---------

Functionally the same thing

``` r
mod %>% zero.re %>% revar
```

    . $omega
    . $...
    .     [,1] [,2]
    . 1:     0    0
    . 2:     0    0
    . 
    . $...
    .     [,1]
    . 3:     0
    . 
    . 
    . $sigma
    . No matrices found

But `$OMEGA` isn't dropped ... just zeroed out. You **could** re-populate that and simulate ETAs again.

`sessionInfo`
=============

``` r
sessionInfo()
```

    . R version 3.3.0 (2016-05-03)
    . Platform: x86_64-apple-darwin13.4.0 (64-bit)
    . Running under: OS X 10.9.5 (Mavericks)
    . 
    . locale:
    . [1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8
    . 
    . attached base packages:
    . [1] stats     grDevices utils     datasets  graphics  methods   base     
    . 
    . other attached packages:
    . [1] knitr_1.14          mrgsolve_0.7.6.9005
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.7               lattice_0.20-34          
    .  [3] digest_0.6.10             dplyr_0.5.0              
    .  [5] assertthat_0.1.0.99       grid_3.3.0               
    .  [7] R6_2.1.3                  DBI_0.5                  
    .  [9] formatR_1.4               magrittr_1.5             
    . [11] evaluate_0.9              stringi_1.1.1            
    . [13] lazyeval_0.2.0            RcppArmadillo_0.7.400.2.0
    . [15] rmarkdown_1.0             tools_3.3.0              
    . [17] stringr_1.1.0             yaml_2.1.13              
    . [19] htmltools_0.3.5           tibble_1.2
