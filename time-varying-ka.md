``` r
library(mrgsolve)
```

    ## mrgsolve: Community Edition

    ## www.github.com/metrumresearchgroup

### About this example

-   We must initialize `TOD` in `$GLOBAL` so that it has some value from the get-go
-   `TAD` and `KA` get declared in `$ODE` but `mrgsolve` initializes them in `$GLOBAL` so we can capture them later on
-   `EVID` and `TIME` are available to check; `TIME` is the "dataset" time
-   `SOLVERTIME` is the according to the solver (equivalent to `T` in NONMEM)
-   Use `TIME` in `$MAIN` and `$TABLE` and use `SOLVERTIME` in `$ODE`

**NOTE** this will break down if the records don't start with a dose and when simulating multiple individuals; but a little book keeping could track when the first dose happened for each individual (*hint*: use `NEWIND`) and then force `KA` to be zero until the first dose.

The code
--------

``` r
code <- '
$PARAM CL=1, VC=20 
KAMAX = 1.1, KAT50 = 12, gam=5.1

$CMT GUT CENT

$GLOBAL double TOD = 0;

$MAIN  if(EVID==1) TOD = TIME;

$ODE 
double TAD  = SOLVERTIME - TOD;
double KA = KAMAX*pow(TAD,gam)/(pow(KAT50,gam) + pow(TAD,gam));

dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;

$CAPTURE KA TAD
'
```

``` r
mod <- mread(code=code, model="timeka")
```

``` r
out <- mod %>% ev(amt=1000, ii=72, addl=3) %>% mrgsim(end=240, delta=0.1)
```

``` r
plot(out)
```

![](img/time-varying-kaunnamed-chunk-6-1.png)

``` r
out %>% plot(KA~.)
```

![](img/time-varying-kaunnamed-chunk-7-1.png)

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
    . [1] knitr_1.12.27        mrgsolve_0.5.12.9000
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.4     lattice_0.20-33 digest_0.6.9    dplyr_0.4.3    
    .  [5] assertthat_0.1  grid_3.2.3      R6_2.1.2        DBI_0.3.1      
    .  [9] formatR_1.3     magrittr_1.5    evaluate_0.8.3  stringi_1.0-1  
    . [13] lazyeval_0.1.10 rmarkdown_0.9.6 tools_3.2.3     stringr_1.0.0  
    . [17] yaml_2.1.13     parallel_3.2.3  htmltools_0.3.5
