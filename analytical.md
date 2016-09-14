``` r
library(mrgsolve)
library(rbenchmark)
library(dplyr)
library(magrittr)
```

Two compartment model with analytical solution
==============================================

-   Use `$PKMODEL`, with `ncmt = 2`
-   Must specify `depot = TRUE` for dosing compartment
-   For 2-compartment model, the default parameterization is: `CL/V2/Q/V3`; add `KA` if `depot = TRUE`

``` r
code <- '
$PARAM TVCL=2.5, TVVC=80, TVQ =8, TVVP = 100, TVKA=1

$CMT GUT CENT PERIPH

$PKMODEL ncmt=2, depot=TRUE

$MAIN
double CL = TVCL*exp(ETA(1));
double V2 = TVVC;
double Q =  TVQ;
double V3 = TVVP*exp(ETA(2));
double KA = TVKA*exp(ETA(3));

$OMEGA cor=TRUE
0.2
0.4 0.5
0.1 0.1 0.2

$TABLE double CP = CENT/V2;

$CAPTURE CP
'
```

``` r
mod <- mcode("analytical-2", code)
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

<img src="img/analytical-unnamed-chunk-9-1.png" style="display: block; margin: auto;" />

One compartment model
=====================

-   The default parameterization is `CL/V` and `KA` if `depot=TRUE`
-   In this example, we change the parameterization to `CLi/Vi/KAi` by setting `trans=11`

``` r
code <- '
$PARAM CL=2.5, V=80, KA=1

$CMT GUT CENT 

$PKMODEL ncmt=1, depot=TRUE, trans=11

$MAIN
double CLi = CL*exp(ETA(1));
double Vi =  V;
double KAi = KA*exp(ETA(2));

$OMEGA cor=TRUE
0.2
0.4 0.5

$TABLE double CP = CENT/V;

$CAPTURE CP
'
```

``` r
mod <- mcode("analytical-1", code)

set.seed(1987)
```

``` r
mod %>% 
  data_set(data) %>% 
  Req(CP) %>%
  mrgsim(end=480) %>% 
  plot
```

<img src="img/analytical-unnamed-chunk-12-1.png" style="display: block; margin: auto;" />

Use `pkmodel()` for simple PK model implementation
==================================================

``` r
mod <- pkmodel(ncmt=2, depot=TRUE) %>% Req(CP)
```

``` r
param(mod)
```

    . 
    .  Model parameters (N=5):
    .  name value . name value
    .  CL   1     | V2   20   
    .  KA   1.1   | V3   100  
    .  Q    20    | .    .

``` r
init(mod)
```

    . 
    .  Model initial conditions (N=3):
    .  name        value . name         value
    .  CENT (2)    0     | PERIPH (3)   0    
    .  DEPOT (1)   0     | . ...        .

``` r
mod %>%
  param(V2 = 12, V3 = 200, Q=1) %>%
  ev(amt=800, rate=4, cmt=2) %>%
  mrgsim(end=3*480, delta=0.1) %>%
  plot(log(CP) ~ .)
```

<img src="img/analytical-unnamed-chunk-16-1.png" style="display: block; margin: auto;" />

`sessionInfo`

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
    . [1] magrittr_1.5        dplyr_0.5.0         rbenchmark_1.0.0   
    . [4] mrgsolve_0.7.6.9005 knitr_1.14         
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.7               lattice_0.20-34          
    .  [3] digest_0.6.10             assertthat_0.1.0.99      
    .  [5] grid_3.3.0                R6_2.1.3                 
    .  [7] DBI_0.5                   formatR_1.4              
    .  [9] evaluate_0.9              stringi_1.1.1            
    . [11] lazyeval_0.2.0            RcppArmadillo_0.7.400.2.0
    . [13] rmarkdown_1.0             tools_3.3.0              
    . [15] stringr_1.1.0             yaml_2.1.13              
    . [17] htmltools_0.3.5           tibble_1.2
