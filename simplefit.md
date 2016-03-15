This is just an example
=======================

-   Don't use `R` + `mrgsolve` to fit PK models like this when you have an alternative (like NONMEM).
-   For the optimizer, see <https://cran.r-project.org/web/packages/minqa/> ; it's the one we use most

``` r
library(dplyr)
library(magrittr)
library(mrgsolve)
library(ggplot2)
```

PK model
========

``` r
code <- '
$GLOBAL
#define CP (CENT/VC)
$PARAM CL = 0.1, VC=0.2, KA=1
$CMT GUT CENT
$ODE 
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;
$CAPTURE CP
'
```

Load and compile

``` r
mod <- mread("pkfit", tempdir(),code)
```

Fit ID 3 from `exTheoph`
========================

``` r
data(exTheoph)
df <- exTheoph %>% filter(ID==3)
obs <- df %>% filter(evid==0)
```

A function to pass to `optim`
=============================

-   First argument is the proposed parameters
-   `pred` is logical; if `TRUE` the function just returns the prediction

``` r
pred <- function(pars,pred=FALSE) {
 
  ##' Get out of log domain
  pars %<>% lapply(exp)
  names(pars) <- names(theta)
  
  ##' Get out with only the predicted
  if(pred) return(mod %>% param(pars) %>% data_set(df) %>% mrgsim %>% as.tbl)
  
  ##' Get a prediction
  out <- 
    mod %>% 
    param(pars) %>%
    data_set(df) %>%
    obsonly %>%
    mrgsim(end=-1)
  
  ##' Maximum likelihood
  return(-1*sum(dnorm(log(obs$conc),
                      log(out$CP), 
                      sqrt(pars$sigma2), log=TRUE)))
  
  ## or OLS below ... but drop sigma2
  #return(sum((out$CP - obs$conc)^2))
  ## 
  
}
```

Initial estimates, on log scale
===============================

``` r
theta <- log(c(CL=0.1, VC=1,KA=1,sigma2=1))
```

``` r
theta
```

    ##        CL        VC        KA    sigma2 
    ## -2.302585  0.000000  0.000000  0.000000

Optimize
========

``` r
fit <- optim(theta,pred, method="Nelder")

fit
```

    ## $par
    ##         CL         VC         KA     sigma2 
    ## -3.1653723 -0.7787774  0.7880707 -5.8787483 
    ## 
    ## $value
    ## [1] -15.20512
    ## 
    ## $counts
    ## function gradient 
    ##      439       NA 
    ## 
    ## $convergence
    ## [1] 0
    ## 
    ## $message
    ## NULL

OFV for initials and final

``` r
pred(theta)
```

    ## [1] 13.98292

``` r
pred(fit$par)
```

    ## [1] -15.20512

Final estimates

``` r
exp(fit$par)
```

    ##          CL          VC          KA      sigma2 
    ## 0.042198428 0.458966801 2.199149457 0.002798286

Get the prediction
==================

``` r
df$PRED <- pred(fit$par, pred=TRUE)$CP 
df$INIT <- pred(theta,   pred=TRUE)$CP
```

Plot

``` r
ggplot(data=df) +
  geom_line(aes(time,INIT), col="darkgreen", lty=2,lwd=1) + 
  geom_line(aes(time,PRED), col="firebrick", lwd=1) +
  geom_point(aes(time,conc)) + ylab("Concentration") 
```

![](simplefit_files/figure-markdown_github/unnamed-chunk-12-1.png)<!-- -->

`sessionInfo`
=============

``` r
sessionInfo()
```

    ## R version 3.2.3 (2015-12-10)
    ## Platform: x86_64-apple-darwin13.4.0 (64-bit)
    ## Running under: OS X 10.9.5 (Mavericks)
    ## 
    ## locale:
    ## [1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8
    ## 
    ## attached base packages:
    ## [1] stats     grDevices utils     datasets  graphics  methods   base     
    ## 
    ## other attached packages:
    ## [1] ggplot2_2.0.0        mrgsolve_0.5.11.9005 magrittr_1.5        
    ## [4] dplyr_0.4.3         
    ## 
    ## loaded via a namespace (and not attached):
    ##  [1] Rcpp_0.12.3      digest_0.6.9     assertthat_0.1   plyr_1.8.3      
    ##  [5] grid_3.2.3       R6_2.1.2         gtable_0.1.2     DBI_0.3.1       
    ##  [9] formatR_1.2.1    scales_0.3.0     evaluate_0.8     stringi_1.0-1   
    ## [13] lazyeval_0.1.10  rmarkdown_0.9.2  labeling_0.3     tools_3.2.3     
    ## [17] stringr_1.0.0    munsell_0.4.3    yaml_2.1.13      parallel_3.2.3  
    ## [21] colorspace_1.2-6 htmltools_0.3    knitr_1.12.3
