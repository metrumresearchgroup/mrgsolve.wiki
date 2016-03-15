``` r
library(MASS)
library(mrgsolve)
library(dplyr)
library(knitr)
opts_chunk$set(comment='.', fig.align="center", fig.width=6, fig.height=4)
```

``` r
data(extran3)
data <- extran3 %>% dplyr::select(-CL,-VC,-KA)
ipar <- extran3 %>% dplyr::select(ID,CL,VC,KA) %>% distinct(ID)
```

Example model
=============

``` r
mod <- mrgsolve:::house()

mod %>% Req(CP) %>% ev(amt=1000) %>% mrgsim %>% plot
```

<img src="simulate_ipred_files/figure-markdown_github/unnamed-chunk-3-1.png" title="" alt="" style="display: block; margin: auto;" />

Approach 1
==========

Our starting material consists of post-hoc EBE

``` r
head(ipar)
```

    .   ID    CL    VC     KA
    . 1  1 1.050 47.80 0.8390
    . 2  2 0.730 30.10 0.0684
    . 3  3 2.820 23.80 0.1180
    . 4  4 0.552 26.30 0.4950
    . 5  5 0.483  4.36 0.1220

Notice that I have `CL`, `VC` and `KA` already in the parameter list

``` r
param(mod)
```

    . 
    .  Model parameters (N=13):
    .  name value . name  value
    .  CL   1     | SEXCL 0.7  
    .  F1   1     | SEXVC 0.85 
    .  IC50 10    | VC    20   
    .  KA   1.2   | WT    70   
    .  KIN  100   | WTCL  0.75 
    .  KOUT 2     | WTVC  1    
    .  SEX  0     | .     .

And my full (includes observations) NONMEM data set

``` r
head(data)
```

    .   ID time cmt evid  amt addl ii rate
    . 1  1    0   1    1 1000    3 24    0
    . 2  1    0   0    0    0    0  0    0
    . 3  1    1   0    0    0    0  0    0
    . 4  1    2   0    0    0    0  0    0
    . 5  1    3   0    0    0    0  0    0
    . 6  1    4   0    0    0    0  0    0

Pass `ipar` in with `idata_set` and `data` with `data_set`

``` r
out1 <- 
  mod %>%
  idata_set(ipar) %>%
  data_set(data) %>%
  Req(DV) %>%
  mrgsim 

out1 %>% plot
```

<img src="simulate_ipred_files/figure-markdown_github/unnamed-chunk-7-1.png" title="" alt="" style="display: block; margin: auto;" />

Approach 2
==========

Merge `ipar` on to `data`. This is same idea as two-stage PK/PD modeling: you ran the PK model and have the EBEs for PK parameters. You attach them to the data set and simulate to estimate the PD model. Maybe your application, you just want to get the PK back. Same idea ... Now, we just pass that data set in via `data_set`

``` r
dat <- left_join(data,ipar)
```

    . Joining by: "ID"

``` r
head(dat)
```

    .   ID time cmt evid  amt addl ii rate   CL   VC    KA
    . 1  1    0   1    1 1000    3 24    0 1.05 47.8 0.839
    . 2  1    0   0    0    0    0  0    0 1.05 47.8 0.839
    . 3  1    1   0    0    0    0  0    0 1.05 47.8 0.839
    . 4  1    2   0    0    0    0  0    0 1.05 47.8 0.839
    . 5  1    3   0    0    0    0  0    0 1.05 47.8 0.839
    . 6  1    4   0    0    0    0  0    0 1.05 47.8 0.839

``` r
out2 <- 
  mod %>%
  data_set(dat) %>%
  Req(DV) %>%
  mrgsim

head(out2)
```

    . Model:  housemodel

    .      ID time       DV
    . [1,]  1    0  0.00000
    . [2,]  1    0  0.00000
    . [3,]  1    1 11.73250
    . [4,]  1    2 16.54770
    . [5,]  1    3 18.37918
    . [6,]  1    4 18.92669

In this setup, approach 1 and approach 2 give identical results

``` r
identical(out1@data, out2@data)
```

    . [1] TRUE

Try dropping the observation records from `dat`
===============================================

``` r
doses <- dat %>% filter(evid !=0)
```

``` r
doses
```

    .   ID time cmt evid  amt addl ii rate    CL    VC     KA
    . 1  1    0   1    1 1000    3 24    0 1.050 47.80 0.8390
    . 2  2    0   2    1 1000    0  0   20 0.730 30.10 0.0684
    . 3  3    0   1    1 1000    0  0    0 2.820 23.80 0.1180
    . 4  3   24   1    1  500    0  0    0 2.820 23.80 0.1180
    . 5  3   48   1    1  500    0  0    0 2.820 23.80 0.1180
    . 6  3   72   1    1 1000    0  0    0 2.820 23.80 0.1180
    . 7  4    0   2    1 2000    2 48  100 0.552 26.30 0.4950
    . 8  5    0   1    1 1000    0  0    0 0.483  4.36 0.1220
    . 9  5   24   1    1 5000    0  0   60 0.483  4.36 0.1220

Now, simulate and let mrgsolve fill in the observations; might be useful if you have really sparse observations. We do this for VPCs and individual plots of `DV`, `IPRED`, and `PRED`.

``` r
out3 <- 
  mod %>%
  data_set(doses) %>%
  Req(DV) %>%
  mrgsim(delta=0.1, end=240)

out3 %>% plot
```

<img src="simulate_ipred_files/figure-markdown_github/unnamed-chunk-14-1.png" title="" alt="" style="display: block; margin: auto;" />

Approach 3
==========

I don't have a great pre-coded example for this, so I'll have to simulate some of this now. But you might be better set up to do it like this.

-   Put `ETA1` and `ETA2` into `$PARAM`
-   You will pass in the `ETA` value from NONMEM and let the covariate model do the work rather than passing in the computed post-hoc parameters
-   The way this is set up, you need to zero out either `ETA1` and `ETA2` or `ETA(1)` and `ETA(2)` (see below)

``` r
code <- '

$PARAM TVCL=1, TVVC=20, TVKA=1.2, ETA1 = 0, ETA2 = 0, WT=70
$CMT GUT CENT
$ADVAN2

$MAIN
pred_CL = TVCL*pow(WT/70,0.75)*exp(ETA1 + ETA(1));
pred_VC = TVVC*pow(WT/70,1);
pred_KA = TVKA*exp(ETA2 + ETA(2));

$OMEGA
1 2
$TABLE table(DV) = CENT/pred_VC;
'
```

``` r
mod <- mread("approach3", tempdir(),code)
```

I'm just going to simulate this:

``` r
set.seed(111) 
myetas <- 
  mvrnorm(5, c(ETA1=0,ETA2=0), mrgsolve::cmat(0.2, 0.7,0.3)) %>% 
  as.data.frame %>% 
  mutate(ID=1:nrow(.))

head(myetas)
```

    .          ETA1       ETA2 ID
    . 1  0.06241509  0.1456828  1
    . 2  0.19015921 -0.4132910  2
    . 3  0.09351813 -0.3251653  3
    . 4 -0.70167366 -1.3578778  4
    . 5  0.03846203 -0.1686875  5

Now, you can do it like approach 1 or 2 above:

``` r
etadata <- left_join(data,myetas)
```

    . Joining by: "ID"

``` r
head(etadata)
```

    .   ID time cmt evid  amt addl ii rate       ETA1      ETA2
    . 1  1    0   1    1 1000    3 24    0 0.06241509 0.1456828
    . 2  1    0   0    0    0    0  0    0 0.06241509 0.1456828
    . 3  1    1   0    0    0    0  0    0 0.06241509 0.1456828
    . 4  1    2   0    0    0    0  0    0 0.06241509 0.1456828
    . 5  1    3   0    0    0    0  0    0 0.06241509 0.1456828
    . 6  1    4   0    0    0    0  0    0 0.06241509 0.1456828

But the key is we put `ETA1` and `ETA2` in the parameter list and pass those data items on either the full data set (with doses) or boil it down to one ID per row and pass it in with `idata_set`

Now simulate. We want to simulate with `ETA1` and `ETA2`, not `ETA(1)` and `ETA(2)` so use `drop.re` to drop `$OMEGA`

``` r
out4 <- 
  mod %>% 
  data_set(etadata) %>%
  Req(DV) %>%
  drop.re %>%
  mrgsim

plot(out4)
```

<img src="simulate_ipred_files/figure-markdown_github/unnamed-chunk-20-1.png" title="" alt="" style="display: block; margin: auto;" />

Let `mrgsolve` fill in the observations

``` r
out5 <- 
  mod %>% 
  data_set(etadata, evid==1) %>%
  Req(DV) %>%
  drop.re %>%
  mrgsim(end=240,delta=0.1)

plot(out5)
```

<img src="simulate_ipred_files/figure-markdown_github/unnamed-chunk-21-1.png" title="" alt="" style="display: block; margin: auto;" />
