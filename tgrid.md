``` r
library(mrgsolve)
```

    ## 
    ## Attaching package: 'dplyr'

    ## The following objects are masked from 'package:stats':
    ## 
    ##     filter, lag

    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, setequal, union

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
idata %>% count(GRP)
```

    . Source: local data frame [3 x 2]
    . 
    .     GRP     n
    .   (int) (int)
    . 1     1    10
    . 2     2    10
    . 3     3    10

We have 3 groups so we need to provide 3 designs

``` r
des1 <- tgrid(0,24,0.1)
des2 <- des
des3 <- c(day1, day1+10*24)
```

``` r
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

![](tgrid_files/figure-markdown_github/unnamed-chunk-17-1.png)<!-- -->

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
    . [1] knitr_1.12.3         dplyr_0.4.3          mrgsolve_0.5.11.9005
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.3     lattice_0.20-33 digest_0.6.9    assertthat_0.1 
    .  [5] grid_3.2.3      R6_2.1.2        DBI_0.3.1       formatR_1.2.1  
    .  [9] magrittr_1.5    evaluate_0.8    stringi_1.0-1   lazyeval_0.1.10
    . [13] rmarkdown_0.9.2 tools_3.2.3     stringr_1.0.0   yaml_2.1.13    
    . [17] parallel_3.2.3  htmltools_0.3
