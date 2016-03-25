``` r
library(mrgsolve)
library(doParallel)
```

    ## Loading required package: foreach

    ## Loading required package: iterators

    ## Loading required package: parallel

``` r
library(ggplot2)
library(dplyr)
```

    ## 
    ## Attaching package: 'dplyr'

    ## The following objects are masked from 'package:stats':
    ## 
    ##     filter, lag

    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, setequal, union

``` r
library(magrittr)
```

    ## 
    ## Attaching package: 'magrittr'

    ## The following object is masked from 'package:mrgsolve':
    ## 
    ##     mod

Parallel computation with `mrgsolve` and `doParallel`
=====================================================

I've been optimizing parameters for a large QSP model with a big data set (&gt; 1000 patients) with lots of doses and other discontinuities (like hemodialysis sessions every 3 days for 6 months). Simulating a single data set takes a couple of minutes if we don't parallelize. That's not super convenient when optimizing parameters and we have a lot of repeated simulation to do.
When I run on our [Metworx](http://www.metworx.com) system with 32 core master node, I can split the data set by `ID` and push each `ID` to a different worker. It speeds things up a lot and I can estimate 6 parameters in 10 or 15 minutes using `newuoa` from [minqa](https://cran.r-project.org/web/packages/minqa/).

Usually, I have been using `mclapply` from the `parallel` package because it is so conveinent and it comes with `R`.
`mclapply` will only work on Mac or UNIX like systems, not Windows systems. I also wondered about extra overhead asssociated with forking processes to do the simulation every time the optimizer had a new set of parameters to evaluate.

This example shows how to do some simple parallelization with the `doParallel` package (<https://cran.r-project.org/web/packages/doParallel/> and [see here](http://blog.revolutionanalytics.com/2015/10/updates-to-the-foreach-package-and-its-friends.html)). `doParallel` will allow you to parallelize on Windows systems and it has a different setup that I'll demo here. After loading a demo model and data set, we will make and register a cluster. We will set up the workers and export some variables. Then run a simulation in parallel. Finally, we will stop the cluster and look at the results.

A demo model and data set
=========================

``` r
code <- '
  $PARAM CL=1.2, VC=50, KA=1.3
  $CMT DEPOT CENT
  $ADVAN2
  $MAIN 
    pred_CL = CL;
    pred_VC = VC;  
    pred_KA = KA;
  $TABLE table(CP) = CENT/VC;
'
```

``` r
mod <- mread("doParallel", tempdir(),code)
```

Data set

``` r
data(exTheoph)
```

``` r
head(exTheoph)
```

    .   ID   WT Dose time  conc cmt  amt evid
    . 1  1 79.6 4.02 0.00  0.00   1 4.02    1
    . 2  1 79.6 4.02 0.25  2.84   0 0.00    0
    . 3  1 79.6 4.02 0.57  6.57   0 0.00    0
    . 4  1 79.6 4.02 1.12 10.50   0 0.00    0
    . 5  1 79.6 4.02 2.02  9.66   0 0.00    0
    . 6  1 79.6 4.02 3.82  8.58   0 0.00    0

Create, register, and set up a cluster
======================================

``` r
cl <- makeCluster(4)
```

``` r
registerDoParallel(cl)
```

My production setup is a little more complicated and I needed to export some variables and functions. You might need to do this too but I don't believe it is absolutely required for this example.

``` r
tend <- 240
tdelta <- 0.1
sofile <- sodll(mod)
```

``` r
clusterExport(cl, s(tend,tdelta,sofile))
```

Set up workers You might have to explicitly load the model shared object

``` r
clusterCall(cl, function() {
  .libPaths("~/Rlibs/lib")
  library(mrgsolve)
  library(dplyr)
  library(magrittr)
  dyn.load(sofile)
})
```

    . [[1]]
    . DLL name: doParallel103c117df05c3
    . Filename:
    .        /private/var/folders/5r/79dbsj0x4637ptj4hnd7kg900000gp/T/RtmpQZrQWG/doParallel103c117df05c3.so
    . Dynamic lookup: TRUE
    . 
    . [[2]]
    . DLL name: doParallel103c117df05c3
    . Filename:
    .        /private/var/folders/5r/79dbsj0x4637ptj4hnd7kg900000gp/T/RtmpQZrQWG/doParallel103c117df05c3.so
    . Dynamic lookup: TRUE
    . 
    . [[3]]
    . DLL name: doParallel103c117df05c3
    . Filename:
    .        /private/var/folders/5r/79dbsj0x4637ptj4hnd7kg900000gp/T/RtmpQZrQWG/doParallel103c117df05c3.so
    . Dynamic lookup: TRUE
    . 
    . [[4]]
    . DLL name: doParallel103c117df05c3
    . Filename:
    .        /private/var/folders/5r/79dbsj0x4637ptj4hnd7kg900000gp/T/RtmpQZrQWG/doParallel103c117df05c3.so
    . Dynamic lookup: TRUE

Run the model in parallel
=========================

We send each `ID` going to a worker in this example. There may be other strategies for splitting the work that will make more sense in your problem.

``` r
out <- foreach(r=exTheoph %>% split(.$ID)) %dopar% {
  mod %>%
    data_set(r) %>%
    mrgsim %>%
    as.tbl
} %>% bind_rows()
```

Close and summarize
===================

``` r
stopCluster(cl)
```

``` r
head(out)
```

    . Source: local data frame [6 x 5]
    . 
    .      ID  time      DEPOT     CENT         CP
    .   (dbl) (dbl)      (dbl)    (dbl)      (dbl)
    . 1     1  0.00 4.02000000 0.000000 0.00000000
    . 2     1  0.25 2.90455996 1.111920 0.02223840
    . 3     1  0.57 1.91608090 2.087845 0.04175690
    . 4     1  1.12 0.93733166 3.032026 0.06064052
    . 5     1  2.02 0.29091676 3.605404 0.07210807
    . 6     1  3.82 0.02802332 3.708273 0.07416547

``` r
ggplot(out, aes(time,CP,group=ID)) + 
  geom_line() + facet_wrap(~ID)
```

![](img/doParallel-unnamed-chunk-15-1.png)<!-- -->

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
    . [1] parallel  stats     grDevices utils     datasets  graphics  methods  
    . [8] base     
    . 
    . other attached packages:
    . [1] knitr_1.12.3         magrittr_1.5         dplyr_0.4.3         
    . [4] ggplot2_2.0.0        doParallel_1.0.10    iterators_1.0.8     
    . [7] foreach_1.4.3        mrgsolve_0.5.11.9005
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.3      munsell_0.4.3    colorspace_1.2-6 R6_2.1.2        
    .  [5] plyr_1.8.3       stringr_1.0.0    tools_3.2.3      grid_3.2.3      
    .  [9] gtable_0.1.2     DBI_0.3.1        htmltools_0.3    yaml_2.1.13     
    . [13] lazyeval_0.1.10  assertthat_0.1   digest_0.6.9     formatR_1.2.1   
    . [17] codetools_0.2-11 evaluate_0.8     rmarkdown_0.9.2  labeling_0.3    
    . [21] stringi_1.0-1    compiler_3.2.3   scales_0.3.0
