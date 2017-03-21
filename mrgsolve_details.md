    library(mrgsolve)
    library(dplyr)
    library(rbenchmark)
    knitr::opts_chunk$set(comment='.')

`mread_cache`
=============

Try caching the model

    mod <- mread_cache("irm1", modlib(), soloc='.')

    . Loading model from cache.

Now read again

    mod <- mread_cache("irm1", modlib(), soloc='.')

    . Loading model from cache.

`loadso`
========

You can always load the model shared object on a worker

    mod <- mread_cache("irm1", modlib(), soloc='.')

    . Loading model from cache.

    mrgsolve:::funset(mod)

    . $symbols
    .     func                 name loaded
    . 1   main   _model_irm1_main__   TRUE
    . 2    ode    _model_irm1_ode__   TRUE
    . 3  table  _model_irm1_table__   TRUE
    . 4 config _model_irm1_config__   TRUE
    . 
    . $shlib
    .                package version compiled
    . 1 irm1-so-305b44e9a8b5   0.8.6     TRUE

    mrgsolve:::pointers(mod)

    . $main
    . <pointer: 0x1057f8db0>
    . attr(,"class")
    . [1] "NativeSymbol"
    . 
    . $ode
    . <pointer: 0x1057f8dd0>
    . attr(,"class")
    . [1] "NativeSymbol"
    . 
    . $table
    . <pointer: 0x1057f8f30>
    . attr(,"class")
    . [1] "NativeSymbol"
    . 
    . $config
    . <pointer: 0x1057f8da0>
    . attr(,"class")
    . [1] "NativeSymbol"

    dyn.unload(mrgsolve:::sodll(mod))

I need to fix this

    mrgsolve:::funset(mod)

    . $symbols
    .     func name loaded
    . 1   main <NA>  FALSE
    . 2    ode <NA>  FALSE
    . 3  table <NA>  FALSE
    . 4 config <NA>  FALSE
    . 
    . $shlib
    .                package version compiled
    . 1 irm1-so-305b44e9a8b5   0.8.6     TRUE

    loadso(mod)

    mrgsolve:::funset(mod)

    . $symbols
    .     func                 name loaded
    . 1   main   _model_irm1_main__   TRUE
    . 2    ode    _model_irm1_ode__   TRUE
    . 3  table  _model_irm1_table__   TRUE
    . 4 config _model_irm1_config__   TRUE
    . 
    . $shlib
    .                package version compiled
    . 1 irm1-so-305b44e9a8b5   0.8.6     TRUE

`readRDS` alternative
=====================

Better than alternative ... maybe not perfect but should work with
parallel better

    x <- sample(1:100)

    print(x[3])

    . [1] 37

    saveRDS(file="x.RDS",x)

    code <- '

    $PLUGIN Rcpp mrgx

    $ENV
    stopifnot(file.exists("x.RDS"))
    x <- readRDS("x.RDS")

    $GLOBAL
    Rcpp::NumericVector x;
    Rcpp::Function print("print");

    $PREAMBLE
    x = mrgx::get<Rcpp::NumericVector>("x", self);
    print(x[2]);

    '

You need to set `project` here ... `readRDS` gets called from the
`project` directory:

    mod <- mcode_cache("readRDS", code, project='.')

    . Compiling readRDS ...

    . done.

    mod %>% mrgsim

    . [1] 37

    . Model:  readRDS.cpp 
    . Dim:    25 x 2 
    . Time:   0 to 24 
    . ID:     1 
    .      ID time
    . [1,]  1    0
    . [2,]  1    1
    . [3,]  1    2
    . [4,]  1    3
    . [5,]  1    4
    . [6,]  1    5
    . [7,]  1    6
    . [8,]  1    7

`qsim`
======

A little quicker (maybe ... ?) and simpler simulation routine. Esp if
you don't have ID-specific dosing events to tease apart. But really
problem dependent ... YMMV.

    mod <- mread_cache("irm1", modlib(),soloc=".")

    . Loading model from cache.

    e <- ev(amt=1000,ii=24,addl=9)
    times <- tgrid(0,240,2)
    recm <- recmatrix(e,times)

    benchmark(a <- qsim(mod,recm), replications=1000,
              b <- mrgsim(mod, events=e, tgrid=times))[,c(1,2,3,4)]

    .                                          test replications elapsed
    . 1                        a <- qsim(mod, recm)         1000   2.012
    . 2 b <- mrgsim(mod, events = e, tgrid = times)         1000   5.255
    .   relative
    . 1    1.000
    . 2    2.612
