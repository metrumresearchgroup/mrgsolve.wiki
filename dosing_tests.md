Dosing Tests
================
Kyle T. Baron

-   [Setup](#setup)
-   [Infusions](#infusions)
    -   [Regular infusion](#regular-infusion)
    -   [With lagtime](#with-lagtime)
    -   [With lagtime and bioav](#with-lagtime-and-bioav)
    -   [With lagtime, bioav, and `rate == -2`](#with-lagtime-bioav-and-rate--2)
    -   [With lagtime, bioav, and `rate == -1`](#with-lagtime-bioav-and-rate--1)
-   [With lagtime, bioav, `rate==-2`, multiple](#with-lagtime-bioav-rate-2-multiple)
-   [Wrapup](#wrapup)

Setup
=====

``` r
library(mrgsolve)
code <- '
$PARAM 
CL = 1, V = 20, 
D1 = 1, R1 = 1, F1 = 1, ALAG1 = 0
mode = 0

$PKMODEL cmt = "CENT"

$MAIN
F_CENT = F1;
ALAG_CENT  = ALAG1;

if(mode==1) {
 R_CENT = R1;
} 

if(mode==2) {
 D_CENT = D1;
}

$TABLE
capture CP = CENT/V;

'

mod <- mcode_cache("foo", code)
mod <- Req(mod, CP)
mod <- update(mod, delta=0.1)
```

Infusions
=========

Regular infusion
----------------

The infusion lasts 5 hours

``` r
mod %>% ev(amt = 100, rate = 100/5) %>% mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-3-1.png)

With lagtime
------------

Infusion runs from 5 to 10

``` r
mod %>% 
  param(ALAG1 = 5) %>% 
  ev(amt = 100, rate = 100/5) %>% 
  mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-4-1.png)

With lagtime and bioav
----------------------

Infusion runs from 5 to 15

``` r
mod %>% 
  param(ALAG1 = 5, F1 = 2) %>% 
  ev(amt = 100, rate = 100/5) %>% 
  mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-5-1.png)

With lagtime, bioav, and `rate == -2`
-------------------------------------

Infusion runs from 5 to 10

``` r
mod %>% 
  param(ALAG1 = 5, F1 = 2, mode = 2, D1 = 5) %>% 
  ev(amt = 100, rate = -2) %>% 
  mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-6-1.png)

With lagtime, bioav, and `rate == -1`
-------------------------------------

Infusion runs from 10 to 20

``` r
mod %>% 
  param(ALAG1 = 10, F1 = 1, mode = 1, R1 = 100/10) %>% 
  ev(amt = 100, rate = -1) %>% 
  mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-7-1.png)

Infusion runs from 5 to 15

``` r
mod %>% 
  param(ALAG1 = 5, F1 = 2, mode = 1, R1 = 100/5) %>% 
  ev(amt = 100, rate = -1) %>% 
  mrgsim %>% plot
```

![](img/dosing_tests-unnamed-chunk-8-1.png)

With lagtime, bioav, `rate==-2`, multiple
=========================================

``` r
mod %>% 
  param(ALAG1 = 5, mode = 2, D1 = 5) %>% 
  ev(amt = 100, rate = -2, ii = 10, addl = 2) %>% 
  mrgsim(end = 50) %>% plot
```

![](img/dosing_tests-unnamed-chunk-9-1.png)

Wrapup
======

``` r
devtools::session_info()
```

    .  setting  value                       
    .  version  R version 3.4.1 (2017-06-30)
    .  system   x86_64, darwin15.6.0        
    .  ui       X11                         
    .  language (EN)                        
    .  collate  en_US.UTF-8                 
    .  tz       America/Chicago             
    .  date     2017-09-12                  
    . 
    .  package       * version     date       source        
    .  assertthat      0.2.0       2017-04-11 CRAN (R 3.4.0)
    .  backports       1.1.0       2017-05-22 CRAN (R 3.4.0)
    .  base          * 3.4.1       2017-07-07 local         
    .  bindr           0.1         2016-11-13 CRAN (R 3.4.0)
    .  bindrcpp        0.2         2017-06-17 cran (@0.2)   
    .  compiler        3.4.1       2017-07-07 local         
    .  datasets      * 3.4.1       2017-07-07 local         
    .  devtools        1.13.2      2017-06-02 CRAN (R 3.4.0)
    .  digest          0.6.12      2017-01-27 CRAN (R 3.4.0)
    .  dplyr           0.7.2       2017-07-20 CRAN (R 3.4.1)
    .  evaluate        0.10.1      2017-06-24 CRAN (R 3.4.0)
    .  glue            1.1.1       2017-06-21 CRAN (R 3.4.0)
    .  graphics      * 3.4.1       2017-07-07 local         
    .  grDevices     * 3.4.1       2017-07-07 local         
    .  grid            3.4.1       2017-07-07 local         
    .  htmltools       0.3.6       2017-04-28 CRAN (R 3.4.0)
    .  knitr           1.16        2017-05-18 CRAN (R 3.4.0)
    .  lattice         0.20-35     2017-03-25 CRAN (R 3.4.1)
    .  lazyeval        0.2.0       2016-06-12 CRAN (R 3.4.0)
    .  magrittr        1.5         2014-11-22 CRAN (R 3.4.0)
    .  memoise         1.1.0       2017-04-21 CRAN (R 3.4.0)
    .  methods       * 3.4.1       2017-07-07 local         
    .  mrgsolve      * 0.8.9.9001  2017-09-13 local         
    .  pkgconfig       2.0.1       2017-03-21 CRAN (R 3.4.0)
    .  R6              2.2.2       2017-06-17 CRAN (R 3.4.0)
    .  Rcpp            0.12.12     2017-07-15 CRAN (R 3.4.0)
    .  RcppArmadillo   0.7.900.2.0 2017-06-04 CRAN (R 3.4.0)
    .  rlang           0.1.2       2017-08-09 CRAN (R 3.4.1)
    .  rmarkdown       1.6         2017-06-15 CRAN (R 3.4.0)
    .  rprojroot       1.2         2017-01-16 CRAN (R 3.4.0)
    .  stats         * 3.4.1       2017-07-07 local         
    .  stringi         1.1.5       2017-04-07 CRAN (R 3.4.0)
    .  stringr         1.2.0       2017-02-18 CRAN (R 3.4.0)
    .  tibble          1.3.4       2017-08-22 CRAN (R 3.4.1)
    .  tools           3.4.1       2017-07-07 local         
    .  utils         * 3.4.1       2017-07-07 local         
    .  withr           2.0.0       2017-07-28 CRAN (R 3.4.1)
    .  yaml            2.1.14      2016-11-12 CRAN (R 3.4.0)
