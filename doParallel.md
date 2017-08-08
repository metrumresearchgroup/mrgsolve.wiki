``` r
library(mrgsolve)
```

``` r
library(doParallel)
```

    . Loading required package: foreach

    . Loading required package: iterators

    . Loading required package: parallel

``` r
library(ggplot2)
library(dplyr)
library(magrittr)
```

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
  $PARAM CL=1.2, V=50, KA=1.3
  $PKMODEL cmt="DEPOT CENT", depot=TRUE
  $TABLE capture CP = CENT/(V/1000);
'
```

``` r
mod <- mcode("doParallel",code)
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

Some variables / data to export to the workers

``` r
tend <- 240
tdelta <- 0.1
```

-   Notice that we export the objects `tend`, `tdelta` and (importantly) the `mod` object to the cluster

``` r
clusterExport(cl, s(tend,tdelta,mod))
```

Set up workers

-   I am explicitly referencing the path to find `R` packages here
-   Also we explicitly load the model shared object into the worker `R` process with the call to `mrgsolve::loadso`

``` r
clusterCall(cl, function() {
  .libPaths("~/Rlibs")
  library(mrgsolve)
  library(dplyr)
  library(magrittr)
  loadso(mod)
})
```

    . [[1]]
    . 
    . 
    . -------- mrgsolve model object (unix) --------
    .   Project: /private/var/fol...mfzgl95fq8mx6tjxkzb71r0000gn/T/RtmpF6xDZC
    .   source:        doParallel.cpp
    .   shared object: doParallel-so-702769e75b95 
    . 
    .   compile date:  
    .   Time:          start: 0 end: 24 delta: 1
    .   >              add: <none>
    .   >              tscale: 1
    . 
    .   Compartments:  DEPOT CENT [2]
    .   Parameters:    CL V KA [3]
    .   Omega:         0x0 
    .   Sigma:         0x0 
    . 
    .   Solver:        atol: 1e-08 rtol: 1e-08
    .   >              maxsteps: 2000 hmin: 0 hmax: 0
    . 
    . 
    . [[2]]
    . 
    . 
    . -------- mrgsolve model object (unix) --------
    .   Project: /private/var/fol...mfzgl95fq8mx6tjxkzb71r0000gn/T/RtmpF6xDZC
    .   source:        doParallel.cpp
    .   shared object: doParallel-so-702769e75b95 
    . 
    .   compile date:  
    .   Time:          start: 0 end: 24 delta: 1
    .   >              add: <none>
    .   >              tscale: 1
    . 
    .   Compartments:  DEPOT CENT [2]
    .   Parameters:    CL V KA [3]
    .   Omega:         0x0 
    .   Sigma:         0x0 
    . 
    .   Solver:        atol: 1e-08 rtol: 1e-08
    .   >              maxsteps: 2000 hmin: 0 hmax: 0
    . 
    . 
    . [[3]]
    . 
    . 
    . -------- mrgsolve model object (unix) --------
    .   Project: /private/var/fol...mfzgl95fq8mx6tjxkzb71r0000gn/T/RtmpF6xDZC
    .   source:        doParallel.cpp
    .   shared object: doParallel-so-702769e75b95 
    . 
    .   compile date:  
    .   Time:          start: 0 end: 24 delta: 1
    .   >              add: <none>
    .   >              tscale: 1
    . 
    .   Compartments:  DEPOT CENT [2]
    .   Parameters:    CL V KA [3]
    .   Omega:         0x0 
    .   Sigma:         0x0 
    . 
    .   Solver:        atol: 1e-08 rtol: 1e-08
    .   >              maxsteps: 2000 hmin: 0 hmax: 0
    . 
    . 
    . [[4]]
    . 
    . 
    . -------- mrgsolve model object (unix) --------
    .   Project: /private/var/fol...mfzgl95fq8mx6tjxkzb71r0000gn/T/RtmpF6xDZC
    .   source:        doParallel.cpp
    .   shared object: doParallel-so-702769e75b95 
    . 
    .   compile date:  
    .   Time:          start: 0 end: 24 delta: 1
    .   >              add: <none>
    .   >              tscale: 1
    . 
    .   Compartments:  DEPOT CENT [2]
    .   Parameters:    CL V KA [3]
    .   Omega:         0x0 
    .   Sigma:         0x0 
    . 
    .   Solver:        atol: 1e-08 rtol: 1e-08
    .   >              maxsteps: 2000 hmin: 0 hmax: 0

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

    . # A tibble: 6 x 5
    .      ID  time      DEPOT     CENT       CP
    .   <dbl> <dbl>      <dbl>    <dbl>    <dbl>
    . 1     1  0.00 4.02000000 0.000000  0.00000
    . 2     1  0.25 2.90455996 1.111920 22.23840
    . 3     1  0.57 1.91608090 2.087845 41.75690
    . 4     1  1.12 0.93733166 3.032026 60.64052
    . 5     1  2.02 0.29091676 3.605404 72.10807
    . 6     1  3.82 0.02802332 3.708273 74.16547

``` r
ggplot(out, aes(time,CP,group=ID)) + 
  geom_line() + facet_wrap(~ID)
```

![](img/doParallel-doParallel-plot-1.png)

``` r
sessionInfo()
```

    . R version 3.4.1 (2017-06-30)
    . Platform: x86_64-apple-darwin15.6.0 (64-bit)
    . Running under: macOS Sierra 10.12.6
    . 
    . Matrix products: default
    . BLAS: /Library/Frameworks/R.framework/Versions/3.4/Resources/lib/libRblas.0.dylib
    . LAPACK: /Library/Frameworks/R.framework/Versions/3.4/Resources/lib/libRlapack.dylib
    . 
    . locale:
    . [1] en_US.UTF-8/en_US.UTF-8/en_US.UTF-8/C/en_US.UTF-8/en_US.UTF-8
    . 
    . attached base packages:
    . [1] parallel  stats     graphics  grDevices utils     datasets  methods  
    . [8] base     
    . 
    . other attached packages:
    . [1] magrittr_1.5        dplyr_0.7.2         ggplot2_2.2.1      
    . [4] doParallel_1.0.10   iterators_1.0.8     foreach_1.4.3      
    . [7] mrgsolve_0.8.6.9000
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.12              knitr_1.16               
    .  [3] bindr_0.1                 munsell_0.4.3            
    .  [5] colorspace_1.3-2          R6_2.2.2                 
    .  [7] RcppArmadillo_0.7.900.2.0 rlang_0.1.1              
    .  [9] plyr_1.8.4                stringr_1.2.0            
    . [11] tools_3.4.1               grid_3.4.1               
    . [13] gtable_0.2.0              htmltools_0.3.6          
    . [15] yaml_2.1.14               lazyeval_0.2.0           
    . [17] rprojroot_1.2             digest_0.6.12            
    . [19] assertthat_0.2.0          tibble_1.3.3             
    . [21] bindrcpp_0.2              codetools_0.2-15         
    . [23] glue_1.1.1                evaluate_0.10.1          
    . [25] rmarkdown_1.6             labeling_0.3             
    . [27] stringi_1.1.5             compiler_3.4.1           
    . [29] scales_0.4.1              backports_1.1.0          
    . [31] pkgconfig_2.0.1
