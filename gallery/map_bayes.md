``` r
library(ggplot2)
library(mrgsolve)
library(minqa)
library(dplyr)
library(magrittr)
```

About
=====

This tutorial illustrates how to do MAP Bayes estimation with `mrgsolve`.
The setup was adapted from an existing project, where only a single individual was considered. With some additional `R` coding, it could be expanded to consider multiple individuals in a single run.

One compartment model, keep it simple for now
=============================================

-   `ETA1` and `ETA2` are in `$PARAM`; will use this to optimize
-   `ETA(1)` and `ETA(2)` and `EPS(1)` are zero until we provide the `$OMEGA` and `$SIGMA` matrices

``` r
code <- '
$SET request=""

$PARAM TVCL=1.5, TVVC=23.4, ETA1=0, ETA2=0

$CMT GUT CENT

$ADVAN2

$OMEGA 0 0
$SIGMA 0

$MAIN
pred_CL = TVCL*exp(ETA1 + ETA(1));
pred_VC = TVVC*exp(ETA2 + ETA(2));

$TABLE 
table(DV) = (CENT/pred_VC)*(1+EPS(1));
table(ETA1) = ETA(1);
table(ETA2) = ETA(2);
'
```

``` r
mod <- mread("map", tempdir(), code)
```

First, simulate some data
=========================

`$OMEGA` and `$SIGMA`;

-   The result may look better or worse depending on what we choose here
-   These will be used to both simulate and fit the data

``` r
omega <- cmat(0.23,-0.78, 0.62)
omega.inv <- solve(omega)
sigma <- matrix(0.0032)
```

Just a single dose to `CENT`

``` r
dose <- ev(amt=750,cmt=2)
```

Take these times

``` r
sampl <- c(0.5,12,24)
```

Simulate

``` r
set.seed(1012) 
sim <- 
  mod %>%
  ev(dose) %>%
  omat(omega) %>%
  smat(sigma) %>%
  carry.out(amt,evid,cmt) %>%
  mrgsim(end=-1, add=sampl)
```

``` r
sim
```

    . Model:  map.cpp 
    . Date:   Tue Mar 15 17:24:03 2016 
    . Dim:    4 x 8 
    . Time:   0 to 24 
    . ID:     1 
    .      ID time evid amt cmt     DV   ETA1    ETA2
    . [1,]  1  0.0    1 750   2 41.067 0.5196 -0.2728
    . [2,]  1  0.5    0   0   0 42.749 0.5196 -0.2728
    . [3,]  1 12.0    0   0   0  6.932 0.5196 -0.2728
    . [4,]  1 24.0    0   0   0  1.375 0.5196 -0.2728
    . [showing 4 significant digits]

Create input for optimization
=============================

``` r
sim %<>% as.data.frame
```

Observed data

``` r
y <- sim %>% filter(evid==0) %>% select(DV) %>% unlist %>% unname
```

Create a data set to use in the optimization

``` r
data <- sim %>% select(-ETA1, -ETA2)
data
```

    .   ID time evid amt cmt        DV
    . 1  1  0.0    1 750   2 41.067037
    . 2  1  0.5    0   0   0 42.749445
    . 3  1 12.0    0   0   0  6.932391
    . 4  1 24.0    0   0   0  1.374557

``` r
y
```

    . [1] 42.749445  6.932391  1.374557

Optimize
========

This function takes in a set of proposed \(\eta\)s and returns the value of the EBE objective function

-   When we do the estimation, the fixed effects and random effect variances are fixed.
-   The estimates are the \(\eta\) for clearance and volume

Arguments:

-   `eta` the current values from the optimizer
-   `y` the observed data
-   `d` the data set that generated `y`
-   `m` the model object
-   `pred` if `TRUE`, just return predicted values

``` r
mapbayes <- function(eta,y,d,m,pred=FALSE) {
    
  sig2 <- as.numeric(sigma)
  eta %<>% as.list
  names(eta) <- names(init)
  eta_m <- eta %>% unlist %>% matrix(nrow=1)
  m %<>% param(eta)
  if(!pred) m %<>% obsonly
  out <- m %>% drop.re() %>% data_set(d) %>% mrgsim
  if(pred) return(out %>% as.tbl)
  # http://www.ncbi.nlm.nih.gov/pmc/articles/PMC3339294/
  sig2j <- out$DV^2*sig2
  sqwres <- log(sig2j) + (1/sig2j)*(y-out$DV)^2
  nOn <- diag(eta_m %*% omega.inv %*% t(eta_m))
  return(sum(sqwres) + nOn)

}
```

Initial estimate

``` r
init <- c(ETA1=-0.3, ETA2=0.2)
```

Fit the data

-   `newuoa` is from the `minqa` package
-   Other optimizers (via `optim`) could probably also be used

``` r
fit <- newuoa(init,mapbayes,y=y,m=mod,d=data)
```

Estimates

``` r
fit$par
```

    . [1]  0.4995400 -0.3274858

Real

``` r
slice(sim,1) %>% select(ETA1, ETA2)
```

    .       ETA1       ETA2
    . 1 0.519569 -0.2727675

Look at the result
==================

A data set and model to get predictions

``` r
pdata <- data %>% filter(evid==1)
pmod <- mod %>% update(end=24, delta=0.1) 
```

Predicted line based on final estimates

``` r
pred <- mapbayes(fit$par,y,pdata,pmod,pred=TRUE) %>% filter(time > 0)
```

Predicted line based on initial estimates

``` r
initial <- mapbayes(init,y,pdata,pmod,pred=TRUE) %>% filter(time > 0)
```

Plot

``` r
ggplot() + 
  geom_line(data=pred, aes(time,DV),col="firebrick", lwd=1) + 
  geom_line(data=initial,aes(time,DV), lty=2, col="darkgreen", lwd=1) + 
  geom_point(data=data %>% filter(evid==0), aes(time,DV), col="darkslateblue",size=3)
```

![](map_bayes_files/figure-markdown_github/unnamed-chunk-21-1.png)<!-- -->
