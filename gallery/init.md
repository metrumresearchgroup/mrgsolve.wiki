``` r
library(mrgsolve)
```

Summary
=======

-   `mrgsolve` keeps a base list of compartments and initial conditions that you can update **either** from `R` or from inside the model specification
    -   When you use `$CMT`, the value in that base list is assumed to be 0 for every compartment
    -   `mrgsolve` will by default use the values in that base list when starting the problem
    -   When only the base list is available, every individual will get the same initial condition
-   You can **override** this base list by including code in `$MAIN` to set the initial condition
    -   Most often, you do this so that the initial is calculated as a function of a parameter
    -   For example, `$MAIN RESP_0 = KIN/KOUT;` when `KIN` and `KOUT` have some value in `$PARAM`
    -   This code in `$MAIN` overwrites the value in the base list for the current `ID`
-   For typical PK/PD type models, we most frequently initialize in `$MAIN`
    -   This is equivalent to what you might do in your NONMEM model
-   For larger systems models, we often just set the initial value via the base list

Make a model only to examine `init` behavior
============================================

Note: `IFLAG` is my invention only for this demo. The demo is always responsible for setting and interpreting the value (it is not reserved in any way and `mrgsolve` does not control the value).

For this demo

-   Compartment `A` initial condition defaults to 0
-   Compartment `A` initial condition will get set to `BASE` **only** if `IFLAG  > 0`
-   Compartment `A` always stays at the initial condition

``` r
code <- '
$PARAM BASE=100, IFLAG = 0

$CMT A

$MAIN

if(IFLAG > 0) A_0 = BASE;

$ODE dxdt_A = 0;
'
```

``` r
mod <- mread("init",tempdir(),code)
```

**Check the initial condition**

``` r
init(mod)
```

    . 
    .  Model initial conditions (N=1):
    .  name    value . name    value
    .  A (1)   0     | . ...   .

Note:

-   We used `$CMT` in the model spec; that implies that the base initial condition for `A` is set to 0
-   In this chunk, the code in `$MAIN` doesn't get run because `IFLAG` is 0
-   So, if we don't update something in `$MAIN` the initial condition is as we set it in the base list

``` r
mod %>% mrgsim %>% plot
```

![](init_files/figure-markdown_github/unnamed-chunk-6-1.png)<!-- -->

**Next, we update the base initial condition for `A` to 50**

Note:

-   The code in `$MAIN` still doesn't get run because `IFLAG` is 0

``` r
mod %>% init(A = 50) %>% mrgsim %>% plot
```

![](init_files/figure-markdown_github/unnamed-chunk-7-1.png)<!-- -->

**Now, turn on `IFLAG`**

Note:

-   Now, that code in `$MAIN` gets run
-   `A_0` is set to the value of `BASE`

``` r
mod %>% param(IFLAG=1) %>% mrgsim %>% plot
```

![](init_files/figure-markdown_github/unnamed-chunk-8-1.png)<!-- -->

``` r
mod %>% param(IFLAG=1, BASE=300) %>% mrgsim %>% plot
```

![](init_files/figure-markdown_github/unnamed-chunk-9-1.png)<!-- -->

Example PK/PD model with initial condition
==========================================

Just to be clear, there is no need to set any sort of flag to set the initial condition.

``` r
code <- '
$PARAM AUC=0, AUC50 = 75, KIN=200, KOUT=5

$CMT RESP

$MAIN 
RESP_0 = KIN/KOUT;

$ODE

dxdt_RESP = KIN*(1-AUC/(AUC50+AUC)) - KOUT*RESP;

'
```

``` r
mod <- mread("init2", tempdir(), code)
```

The initial condition is set to 40 per the values of `KIN` and `KOUT`

``` r
mod %>% mrgsim %>% plot
```

![](init_files/figure-markdown_github/unnamed-chunk-12-1.png)<!-- -->

Even when we change `RESP_0` in `R`, the calculation in `$MAIN` gets the final say

``` r
mod %>% init(RESP=1E9) %>% mrgsim
```

    . Model:  init2.cpp 
    . Date:   Tue Mar 15 17:23:19 2016 
    . Dim:    25 x 3 
    . Time:   0 to 24 
    . ID:     1 
    .      ID time RESP
    . [1,]  1    0   40
    . [2,]  1    1   40
    . [3,]  1    2   40
    . [4,]  1    3   40
    . [5,]  1    4   40
    . [showing 4 significant digits]

Remember: calling `init` will let you check to see what is going on
===================================================================

-   It's a good idea to get in the habit of doing this when things aren't clear
-   `init` first takes the base initial condition list, then calls `$MAIN` and does any calculation you have in there; so the result is the calculated initials

``` r
init(mod)
```

    . 
    .  Model initial conditions (N=1):
    .  name       value . name    value
    .  RESP (1)   40    | . ...   .

``` r
mod %>% param(KIN=100) %>% init
```

    . 
    .  Model initial conditions (N=1):
    .  name       value . name    value
    .  RESP (1)   20    | . ...   .

Extra bonus
===========

Set initial conditions via `idata`

Go back to house model

``` r
mod <- mrgsolve:::house()
```

``` r
init(mod)
```

    . 
    .  Model initial conditions (N=3):
    .  name       value . name       value
    .  CENT (2)   0     | RESP (3)   50   
    .  GUT (1)    0     | . ...      .

Notes

-   In `idata` (only), include a column with `CMT_0` (like you'd do in `$MAIN`).
-   When each ID is simulated, the `idata` value will override the base initial list for that subject.
-   But note that if `CMT_0` is set in `$MAIN`, that will override the `idata` update.

``` r
idata <- expand.idata(CENT_0 = seq(0,25,1))
```

``` r
idata %>% head
```

    .   ID CENT_0
    . 1  1      0
    . 2  2      1
    . 3  3      2
    . 4  4      3
    . 5  5      4
    . 6  6      5

``` r
out <- 
  mod %>% 
  idata_set(idata) %>% 
  mrgsim(end=40)
```

``` r
plot(out, CENT~.)
```

![](init_files/figure-markdown_github/unnamed-chunk-19-1.png)<!-- -->

`sessionInfo`
=============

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
    . [1] mrgsolve_0.5.11.9005 knitr_1.12.3        
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.3     lattice_0.20-33 digest_0.6.9    dplyr_0.4.3    
    .  [5] assertthat_0.1  grid_3.2.3      R6_2.1.2        DBI_0.3.1      
    .  [9] formatR_1.2.1   magrittr_1.5    evaluate_0.8    stringi_1.0-1  
    . [13] lazyeval_0.1.10 rmarkdown_0.9.2 tools_3.2.3     stringr_1.0.0  
    . [17] yaml_2.1.13     parallel_3.2.3  htmltools_0.3
