``` r
library(mrgsolve)
```

Time Grid Objects in mrgsolve
=============================

Simulation times in `mrgsolve`
------------------------------

``` r
mod <- mrgsolve:::house() %>% Req(CP) %>% ev(amt=1000,ii=24, addl=1000) 
```

`mrgsolve` keeps track of a simulation `start` and `end` time and a fixed size step between `start` and `end` (called `delta`). `mrgsolve` also keeps an arbitrary vector of simulation times called `add`.

``` r
mod %>%
  mrgsim(end=4,delta=2,add=c(7,9,50)) %>%
  as.data.frame
```

    .   ID time       CP
    . 1  1    0  0.00000
    . 2  1    0  0.00000
    . 3  1    2 42.47580
    . 4  1    4 42.28701
    . 5  1    7 36.75460
    . 6  1    9 33.26649
    . 7  1   50 60.97754

`tgrid` objects
===============

The `tgrid` object abstracts this setup and allows us to make complicated sampling designs from elementary building blocks.

Make a day 1 sampling with intensive sampling around the peak and sparser otherwise

``` r
peak1 <- tgrid(1,4,0.1)
sparse1 <- tgrid(0,24,4)
```

Use the `c` operator to combine simpler designs into more complicated designs.

``` r
day1 <- c(peak1,sparse1)
```

Check this by calling `stime`

``` r
stime(day1)
```

    .  [1]  0.0  1.0  1.1  1.2  1.3  1.4  1.5  1.6  1.7  1.8  1.9  2.0  2.1  2.2
    . [15]  2.3  2.4  2.5  2.6  2.7  2.8  2.9  3.0  3.1  3.2  3.3  3.4  3.5  3.6
    . [29]  3.7  3.8  3.9  4.0  8.0 12.0 16.0 20.0 24.0

Pass this object in to `mrgsim` as `tgrid`. It will override the default `start/end/delta/add` sequence.

``` r
mod %>% 
  mrgsim(tgrid=day1) %>%
  plot(type='b')
```

![](tgrid_files/figure-markdown_github/unnamed-chunk-8-1.png)<!-- -->

Now, look at both day 1 and day 10

Adding a number to a `tgrid` object will offset those times by that amount.

``` r
des <- c(day1, day1+10*24)
```

``` r
mod %>% 
  mrgsim(tgrid=des) %>%
  plot(type='b')
```

![](tgrid_files/figure-markdown_github/unnamed-chunk-10-1.png)<!-- -->

Pick up day 5 as well

``` r
des <- c(des, day1+5*24)
```

``` r
mod %>% 
  mrgsim(tgrid=des) %>%
  plot(type='b')
```

![](tgrid_files/figure-markdown_github/unnamed-chunk-12-1.png)<!-- -->

Assign different designs to different individuals
=================================================

First, make an `idata` data set and include a column grouping individuals by design

``` r
idata <- expand.idata(ID=1:10, GRP=1:3)
```

``` r
head(idata)
```

    .   ID GRP
    . 1  1   1
    . 2  2   1
    . 3  3   1
    . 4  4   1
    . 5  5   1
    . 6  6   1

We have 3 groups so we need to provide 3 designs

``` r
des1 <- tgrid(0,24,0.1)
des2 <- des
des3 <- c(day1, day1+10*24)

set.seed(2223)
```

``` r
mod %>%
  idata_set(idata) %>%
  omat(dmat(0.1,0.1,0.1,0.1)) %>%
  carry.out(GRP) %>%
  mrgsim(descol="GRP", deslist=list(des1,des2,des3)) %>%
  plot(CP~time|factor(GRP), scales="free", layout=c(1,3))
```

![](tgrid_files/figure-markdown_github/unnamed-chunk-16-1.png)<!-- -->
