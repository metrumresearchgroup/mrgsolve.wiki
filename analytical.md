``` r
library(mrgsolve)
library(rbenchmark)
library(dplyr)
library(magrittr)
```

Two compartment model with analytical solution
==============================================

-   Set `pred_CL`, `pred_V2`, `pred_Q`, and `pred_V3` in `$MAIN`
-   Optionally set `pred_KA` (if model has first-order absorption)
-   You **must** declare 3 compartments
    -   You chose the names
    -   First: dosing depot, second: central, third: peripheral
-   Include `$ADVAN4` block
-   For one compartment model
    -   Include `$ADVAN2` block
    -   Set `pred_CL`, `pred_VC`, and maybe `pred_KA`

``` r
code <- '
$PARAM TVCL=2.5, TVVC=80, TVQ =8, TVVP = 100, TVKA=1

$CMT GUT CENT PERIPH

$ADVAN4

$MAIN
pred_CL = TVCL*exp(ETA(1));
pred_V2 = TVVC;
pred_Q =  TVQ;
pred_V3 = TVVP*exp(ETA(2));
pred_KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2
0.4 0.5
0.1 0.1 0.2

$TABLE table(CP) = CENT/pred_V2;
'
```

``` r
mod <- mread("analytical", tempdir(), code)
```

A population data set
=====================

``` r
data <- expand.ev(ID=1:10, amt=1000, cmt=2, rate=50, ii=48, addl=4)
```

Simulate
========

``` r
set.seed(1987)
```

``` r
mod %>% 
  data_set(data) %>% 
  Req(CP) %>%
  mrgsim(end=480) %>% 
  plot
```

<img src="analytical_files/figure-markdown_github/unnamed-chunk-9-1.png" title="" alt="" style="display: block; margin: auto;" />

`sessionInfo`

``` r
sessionInfo()
```

    . R version 3.2.3 (2015-12-10)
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
    . [1] magrittr_1.5         dplyr_0.4.3          rbenchmark_1.0.0    
    . [4] mrgsolve_0.5.11.9005 knitr_1.12.3        
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.3     lattice_0.20-33 digest_0.6.9    assertthat_0.1 
    .  [5] grid_3.2.3      R6_2.1.2        DBI_0.3.1       formatR_1.2.1  
    .  [9] evaluate_0.8    stringi_1.0-1   lazyeval_0.1.10 rmarkdown_0.9.2
    . [13] tools_3.2.3     stringr_1.0.0   yaml_2.1.13     parallel_3.2.3 
    . [17] htmltools_0.3
