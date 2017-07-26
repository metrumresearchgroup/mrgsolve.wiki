-   [Install `mrgsolve`](#install-mrgsolve)
-   [Get help](#get-help)
-   [Get started](#get-started)
-   [About the model specification file](#about-the-model-specification-file)
-   [Basic interaction with model and output](#basic-interaction-with-model-and-output)
    -   [Check names and values for parameters and initial conditions](#check-names-and-values-for-parameters-and-initial-conditions)
    -   [Change the value of a parameter](#change-the-value-of-a-parameter)
    -   [Change the simulation times](#change-the-simulation-times)
    -   [Request certain outputs](#request-certain-outputs)
    -   [Coerce output to different `R` objects](#coerce-output-to-different-r-objects)
-   [Implement PK dosing events or other interventions into the simulation](#implement-pk-dosing-events-or-other-interventions-into-the-simulation)
    -   [Implement an intervention via events object](#implement-an-intervention-via-events-object)
    -   [Implement events via data set](#implement-events-via-data-set)
    -   [Request only observation records in simulated output](#request-only-observation-records-in-simulated-output)
-   [Quick sensitivity analysis](#quick-sensitivity-analysis)
-   [Manipulate the value of parameters in the simulation](#manipulate-the-value-of-parameters-in-the-simulation)
    -   [Passing individual level parameters into the problem](#passing-individual-level-parameters-into-the-problem)
    -   [Pass in parameters on the data set](#pass-in-parameters-on-the-data-set)
    -   [Parameter update hierarchy](#parameter-update-hierarchy)
    -   [Copy input data set columns into simulated output](#copy-input-data-set-columns-into-simulated-output)
-   [Do simulations with more complexity](#do-simulations-with-more-complexity)
    -   [Simulate from a data set](#simulate-from-a-data-set)
    -   [Do population simulation](#do-population-simulation)
    -   [Do sensitivity analysis](#do-sensitivity-analysis)
-   [Session Info](#session-info)

<HR>
Load packages required for these examples

``` r
library(mrgsolve)
library(dplyr)
library(ggplot2)
library(magrittr)
```

Install `mrgsolve`
==================

Important: see the `mrgsolve` installation guide for information on compilers and installation of dependencies.

Required packages: `Rcpp`, `RcppArmadillo`, `dplyr`. These packages need to be installed in order to install `mrgsolve`. Note that `BH`, `Rcpp`, and `RcppArmadillo` must be installed from source (see the installation guide). See the package DESCRIPTION file for other "suggested" packages that may be needed to execute certain specific tasks.

To install version `0.w.xyz`, use the `R` command

``` r
install.packages("mrgsolve_0.w.xyz.tar.gz", type="source", repos=NULL)
```

Get help
========

From `R` help files

``` r
?mrgsolve
?exdatasets
?reserved
?update
?mrgsim
?mrgsims
```

Get started
===========

Try loading a model from the mrgsolve internal repository:

Compile and load

``` r
mod <- mread("pkpdExample", modlib())
```

This is an indirect response model driven by continuous PK

``` r
see(mod)
```

    . 
    . Model file:  pkpdExample.cpp 
    .  $PARAM
    .  KA = 1.2, CL = 1, VC = 25
    .  KIN = 100, KOUT = 2, EC50 = 4
    .  
    .  $CMT GUT CENT RESP
    .  
    .  $SET delta= 0.25
    .  
    .  $GLOBAL
    .  #define CP (CENT/VC)
    .  
    .  $MAIN
    .  RESP_0 = KIN/KOUT;
    .  
    .  $ODE
    .  dxdt_GUT = -KA*GUT;
    .  dxdt_CENT = KA*GUT - (CL/VC)*CENT;
    .  
    .  double INH = CP/(EC50+CP);
    .  dxdt_RESP = KIN*(1-INH) - RESP*KOUT;
    .  
    .  $CAPTURE CP
    .  
    .  
    .  
    . 

Simulate. In this example, we modify the initial condition of the `GUT` compartment to 1000 units.

``` r
out <- mod %>% init(GUT=1000) %>% mrgsim(delta=0.1,end=168)
```

``` r
out
```

    . Model:  pkpdExample.cpp 
    . Dim:    1681 x 6 
    . Time:   0 to 168 
    . ID:     1 
    .      ID time    GUT  CENT  RESP     CP
    . [1,]  1  0.0 1000.0   0.0 50.00  0.000
    . [2,]  1  0.1  886.9 112.8 46.88  4.514
    . [3,]  1  0.2  786.6 212.5 41.84  8.499
    . [4,]  1  0.3  697.7 300.4 36.80 12.016
    . [5,]  1  0.4  618.8 377.9 32.18 15.118
    . [6,]  1  0.5  548.8 446.3 28.12 17.850
    . [7,]  1  0.6  486.8 506.4 24.59 20.257
    . [8,]  1  0.7  431.7 559.3 21.56 22.373

``` r
plot(out)
```

<img src="img/howdo-unnamed-chunk-8-1.png" style="display: block; margin: auto;" />

About the model specification file
==================================

For more information, see [the user guide](http://mrgsolve.github.io/user_guide/model-specification.html). A brief overview is included below.

1.  <font id="dsbb">`$PROB`</font> gives you a space to document the model; this text is completely ignored by `mrgsolve`.
2.  <font id="dsbb">`$PARAM`</font> allows you to name and set the value of input parameters. The data items here can either be parameters (like `CL` or `KA`) or other data items like `WT` or `FLAG`. You must use a valid name for every parameter (avoid punctuation other than `_`) and you must assign a value. But note that items listed in `$PARAM` can be updated in `R` after the model is compiled. Parameter values are also updated when a column with the same name is included in the input data set.
3.  <font id="dsbb">`$CMT`</font> allows you to name the compartments in the model. The compartment names should not conflict with parameter names. The order in which the compartments are declared also defines the compartment numbers (only needed for determining dosing events).
4.  <font id="alert">`$MAIN`</font> functions like `$PK`, allowing you to interact with the input data and derive new variables prior to solving the differential equations on the current data record. The code in this block must be valid C++ code, so every line must end with `;`.
5.  <font id="alert">`$ODE`</font> is the code block where you can specify the differential equations. This will be `C++` code, so every line must end with `;`. The left hand side is `dxtd_CMT`, where `CMT` is the compartment name. You should write a differential equation for every compartment (even if it is only `dxdt_CMT = 0;`). Notice that we make reference to data items like `GUT` (the amount in the `GUT` compartment) and `KA` (the absorption rate constant) that we specified in `$PARAM`.
6.  <font id="alert">`$TABLE`</font> allows you to include derived quantities in the simulated output. `$TABLE` must also be syntactically correct `C++` code.
7.  <font id="dsbb">`$CAPTURE`</font> allows users to capture variables into simulated output.

<font id="alert">NOTE:</font> Code blocks in <font color="firebrick">red</font> are blocks containing `C++` code; every line in these blocks should end with `;`.

Basic interaction with model and output
=======================================

Check names and values for parameters and initial conditions
------------------------------------------------------------

``` r
param(mod)
```

    . 
    .  Model parameters (N=6):
    .  name value . name value
    .  CL   1     | KIN  100  
    .  EC50 4     | KOUT 2    
    .  KA   1.2   | VC   25

``` r
init(mod)
```

    . 
    .  Model initial conditions (N=3):
    .  name       value . name       value
    .  CENT (2)   0     | RESP (3)   50   
    .  GUT (1)    0     | . ...      .

Change the value of a parameter
-------------------------------

Note: this section illustrates basic interaction with the model object to update the value of a parameter. Sometimes persistent changes in the parameter values are desired. However, a more efficient way to simulate under a large number of parameter values is to pass parameters in via an input data set. See below.

``` r
mod <- param(mod, CL=2.2)
```

This permanently changes the value of `CL` in `mod`. To update on the fly:

``` r
out <- mod %>%
  param(CL=1.8) %>% 
  mrgsim()
```

Check the value of `CL` in `out`

``` r
param(out)
```

    . 
    .  Model parameters (N=6):
    .  name value . name value
    .  CL   1.8   | KIN  100  
    .  EC50 4     | KOUT 2    
    .  KA   1.2   | VC   25

Update a parameter used to define an initial condition

``` r
mod %>% init
```

    . 
    .  Model initial conditions (N=3):
    .  name       value . name       value
    .  CENT (2)   0     | RESP (3)   50   
    .  GUT (1)    0     | . ...      .

``` r
mod %>% param(KOUT=5) %>% init
```

    . 
    .  Model initial conditions (N=3):
    .  name       value . name       value
    .  CENT (2)   0     | RESP (3)   20   
    .  GUT (1)    0     | . ...      .

Change the simulation times
---------------------------

To simulate from time 0 to 72 with a simulated value every 3 time units as well as times 0.25, 0.5, 1, and 2:

``` r
out <- mod %>%
  init(GUT=100) %>%
  update(end=72, delta=3, add=c(0.25, 0.5, 1, 2)) %>%
  mrgsim 

range(out$time)
```

    . [1]  0 72

``` r
head(out, n=8)
```

    . Model:  pkpdExample

    .   ID time          GUT     CENT     RESP       CP
    . 1  1 0.00 1.000000e+02  0.00000 50.00000 0.000000
    . 2  1 0.25 7.408182e+01 25.62108 47.57083 1.024843
    . 3  1 0.50 5.488116e+01 44.04414 43.32944 1.761765
    . 4  1 1.00 3.011942e+01 66.32014 35.93824 2.652806
    . 5  1 2.00 9.071795e+00 80.70864 29.19983 3.228345
    . 6  1 3.00 2.732372e+00 79.92624 27.87119 3.197050
    . 7  1 6.00 7.465859e-02 63.56512 30.06104 2.542605
    . 8  1 9.00 2.039951e-03 48.87600 33.09350 1.955040

Request certain outputs
-----------------------

By default, all compartments and tabled items will show up in the simulated output. `mrgsolve` also lets you customize output from the `R` side.
You can request certain compartments or derived variables to show up in the output (and preventing other compartments or derived variables from showing up).

Use `Req` to request only `CP` and `RESP`

``` r
out <- mod %>% 
  init(GUT=100) %>%
  Req(CP,RESP) %>%
  mrgsim
```

``` r
out
```

    . Model:  pkpdExample.cpp 
    . Dim:    97 x 4 
    . Time:   0 to 24 
    . ID:     1 
    .      ID time  RESP    CP
    . [1,]  1 0.00 50.00 0.000
    . [2,]  1 0.25 47.57 1.025
    . [3,]  1 0.50 43.33 1.762
    . [4,]  1 0.75 39.27 2.286
    . [5,]  1 1.00 35.94 2.653
    . [6,]  1 1.25 33.38 2.904
    . [7,]  1 1.50 31.49 3.069
    . [8,]  1 1.75 30.14 3.172

`ID` and `time` will show up regardless of what was requested.

Coerce output to different `R` objects
--------------------------------------

``` r
out <- mod %>% init(GUT=100) %>% mrgsim(end=2)
```

``` r
as.data.frame(out)
```

    .   ID time        GUT     CENT     RESP       CP
    . 1  1 0.00 100.000000  0.00000 50.00000 0.000000
    . 2  1 0.25  74.081822 25.62108 47.57083 1.024843
    . 3  1 0.50  54.881164 44.04414 43.32944 1.761765
    . 4  1 0.75  40.656966 57.14689 39.27303 2.285876
    . 5  1 1.00  30.119421 66.32014 35.93824 2.652806
    . 6  1 1.25  22.313016 72.59395 33.37685 2.903758
    . 7  1 1.50  16.529889 76.73116 31.48753 3.069247
    . 8  1 1.75  12.245643 79.29665 30.13650 3.171866
    . 9  1 2.00   9.071795 80.70864 29.19983 3.228345

``` r
as.matrix(out)
```

    .       ID time        GUT     CENT     RESP       CP
    .  [1,]  1 0.00 100.000000  0.00000 50.00000 0.000000
    .  [2,]  1 0.25  74.081822 25.62108 47.57083 1.024843
    .  [3,]  1 0.50  54.881164 44.04414 43.32944 1.761765
    .  [4,]  1 0.75  40.656966 57.14689 39.27303 2.285876
    .  [5,]  1 1.00  30.119421 66.32014 35.93824 2.652806
    .  [6,]  1 1.25  22.313016 72.59395 33.37685 2.903758
    .  [7,]  1 1.50  16.529889 76.73116 31.48753 3.069247
    .  [8,]  1 1.75  12.245643 79.29665 30.13650 3.171866
    .  [9,]  1 2.00   9.071795 80.70864 29.19983 3.228345

``` r
as_data_frame(out)
```

    . # A tibble: 9 x 6
    .      ID  time        GUT     CENT     RESP       CP
    .   <dbl> <dbl>      <dbl>    <dbl>    <dbl>    <dbl>
    . 1     1  0.00 100.000000  0.00000 50.00000 0.000000
    . 2     1  0.25  74.081822 25.62108 47.57083 1.024843
    . 3     1  0.50  54.881164 44.04414 43.32944 1.761765
    . 4     1  0.75  40.656966 57.14689 39.27303 2.285876
    . 5     1  1.00  30.119421 66.32014 35.93824 2.652806
    . 6     1  1.25  22.313016 72.59395 33.37685 2.903758
    . 7     1  1.50  16.529889 76.73116 31.48753 3.069247
    . 8     1  1.75  12.245643 79.29665 30.13650 3.171866
    . 9     1  2.00   9.071795 80.70864 29.19983 3.228345

Implement PK dosing events or other interventions into the simulation
=====================================================================

In the examples above, we already saw how to set the initial condition for a compartment, thus mimicing a dose at the very start of the simulation.

In this section, we'll see how to use event objects and input data sets.

Available interventions and corresponding `evid`:

-   Bolus dosing (`evid` 1, with `rate`==0)
-   Zero order infusion (`evid` 1, with `rate` &gt; 0)
-   Other type event (`evid` 2)
-   Compartment reset (`evid` 3)
-   Reset and dose (`evid` 4)
-   Replace the amount in a specific compartment (`evid` 8)

Implement an intervention via events object
-------------------------------------------

An events object is a quick an easy way to look at an intervention or set of interventions in a model.

``` r
mod %>%
  ev(amt=1000, ii=24, rate=200, addl=9, cmt=2) %>%
  mrgsim(end=360, delta=0.1) %>%
  plot(CP~.)
```

<img src="img/howdo-unnamed-chunk-23-1.png" style="display: block; margin: auto;" />

Create some event objects using the `ev` function

``` r
load <- ev(amt=1000)
maint <- ev(time=6,amt=200, ii=12, addl=100)
```

``` r
load 
```

    . Events:
    .   time cmt  amt evid
    . 1    0   1 1000    1

``` r
maint
```

    . Events:
    .   time cmt amt ii addl evid
    . 1    6   1 200 12  100    1

This looks like a mini data set with no observation records. When we simulate with this events object, the dosing events are implemented and observations are filled in by the grid of observation times set in the model object.

Combine event objects with `+` operator

``` r
load + maint
```

    . Events:
    .   time cmt  amt evid ii addl
    . 1    0   1 1000    1  0    0
    . 2    6   1  200    1 12  100

or use the `%then%` operator to have one set of events start when another set finishes.

``` r
per1 <- ev(time=12,amt=600, ii=24, addl=9) 
per2 <- ev(amt=300, ii=12, addl=19)
```

``` r
per1 %then% per2
```

    . Events:
    .   time cmt amt ii addl evid
    . 1   12   1 600 24    9    1
    . 2  252   1 300 12   19    1

``` r
cross <- per1 %then% per2 %then% ev(amt=5000,rate=50)
```

``` r
cross
```

    . Events:
    .   time cmt  amt ii addl evid rate
    . 1   12   1  600 24    9    1    0
    . 2  252   1  300 12   19    1    0
    . 3  492   1 5000  0    0    1   50

To simulate with an events object, pass in via `ev`

``` r
out <- mod %>% ev(cross) %>% mrgsim(end=700)
```

``` r
plot(out, RESP+CP~.)
```

<img src="img/howdo-unnamed-chunk-30-1.png" style="display: block; margin: auto;" />

Implement events via data set
-----------------------------

See `?exdatasets` help topic for example data sets and `?data_set` for data set requirements.

First, load a data set that has no observation records

``` r
data(extran1)
```

``` r
extran1
```

    .   ID  amt cmt time addl ii rate evid
    . 1  1 1000   1    0    3 24    0    1
    . 2  2 1000   2    0    0  0   20    1
    . 3  3 1000   1    0    0  0    0    1
    . 4  3  500   1   24    0  0    0    1
    . 5  3  500   1   48    0  0    0    1
    . 6  3 1000   1   72    0  0    0    1
    . 7  4 2000   2    0    2 48  100    1
    . 8  5 1000   1    0    0  0    0    1
    . 9  5 5000   1   24    0  0   60    1

There are 5 subjects with bolus or infusion doses, but no observation records.

We pass this data set into the problem with the `data_set` function

``` r
out <- mod %>% data_set(extran1) %>% mrgsim(end=240)
```

``` r
plot(out, CP+RESP~time|factor(ID))
```

<img src="img/howdo-unnamed-chunk-34-1.png" style="display: block; margin: auto;" />

`mrgsolve` simulates each subject with the time grid found in the model object

``` r
mod
```

    . 
    . 
    . -------- mrgsolve model object (unix) --------
    .   Project: /Users/kyleb/Rlibs/mrgsolve/models
    .   source:        pkpdExample.cpp
    .   shared object: pkpdExample-so-484e34af434c 
    . 
    .   compile date:  
    .   Time:          start: 0 end: 24 delta: 0.25
    .   >              add: <none>
    .   >              tscale: 1
    . 
    .   Compartments:  GUT CENT RESP [3]
    .   Parameters:    KA CL VC KIN KOUT EC50 [6]
    .   Omega:         0x0 
    .   Sigma:         0x0 
    . 
    .   Solver:        atol: 1e-08 rtol: 1e-08
    .   >              maxsteps: 2000 hmin: 0 hmax: 0

The current simulation times can be checked with `stime`

``` r
stime(mod)
```

    .  [1]  0.00  0.25  0.50  0.75  1.00  1.25  1.50  1.75  2.00  2.25  2.50
    . [12]  2.75  3.00  3.25  3.50  3.75  4.00  4.25  4.50  4.75  5.00  5.25
    . [23]  5.50  5.75  6.00  6.25  6.50  6.75  7.00  7.25  7.50  7.75  8.00
    . [34]  8.25  8.50  8.75  9.00  9.25  9.50  9.75 10.00 10.25 10.50 10.75
    . [45] 11.00 11.25 11.50 11.75 12.00 12.25 12.50 12.75 13.00 13.25 13.50
    . [56] 13.75 14.00 14.25 14.50 14.75 15.00 15.25 15.50 15.75 16.00 16.25
    . [67] 16.50 16.75 17.00 17.25 17.50 17.75 18.00 18.25 18.50 18.75 19.00
    . [78] 19.25 19.50 19.75 20.00 20.25 20.50 20.75 21.00 21.25 21.50 21.75
    . [89] 22.00 22.25 22.50 22.75 23.00 23.25 23.50 23.75 24.00

Now, load a data set with events and observations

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

When we simulate from this data set, all dosing events and observations will come from the data set.

``` r
out <- mod %>% data_set(exTheoph) %>% mrgsim
```

``` r
plot(out, CP~time|factor(ID), type='b')
```

<img src="img/howdo-unnamed-chunk-40-1.png" style="display: block; margin: auto;" />

See the `obsaug` argument to `mrgsim` to pad the output with extra observations when simulating from a data set that includes `evid` 0 and `evid` 1 records.

Request only observation records in simulated output
----------------------------------------------------

See also `?mrgsim`

``` r
out
```

    . Model:  pkpdExample.cpp 
    . Dim:    132 x 6 
    . Time:   0 to 24.65 
    . ID:     12 
    .      ID time      GUT  CENT  RESP      CP
    . [1,]  1 0.00 4.020000 0.000 50.00 0.00000
    . [2,]  1 0.25 2.978089 1.030 49.89 0.04120
    . [3,]  1 0.57 2.028470 1.937 49.58 0.07748
    . [4,]  1 1.12 1.048417 2.800 49.05 0.11198
    . [5,]  1 2.02 0.356038 3.247 48.57 0.12990
    . [6,]  1 3.82 0.041060 3.055 48.48 0.12221
    . [7,]  1 5.10 0.008838 2.760 48.60 0.11040
    . [8,]  1 7.03 0.000872 2.336 48.81 0.09344

``` r
mod %>% data_set(exTheoph) %>% carry.out(evid) %>% obsonly %>% mrgsim 
```

    . Model:  pkpdExample.cpp 
    . Dim:    120 x 7 
    . Time:   0.25 to 24.65 
    . ID:     12 
    .      ID time evid       GUT  CENT  RESP      CP
    . [1,]  1 0.25    0 2.978e+00 1.030 49.89 0.04120
    . [2,]  1 0.57    0 2.028e+00 1.937 49.58 0.07748
    . [3,]  1 1.12    0 1.048e+00 2.800 49.05 0.11198
    . [4,]  1 2.02    0 3.560e-01 3.247 48.57 0.12990
    . [5,]  1 3.82    0 4.106e-02 3.055 48.48 0.12221
    . [6,]  1 5.10    0 8.838e-03 2.760 48.60 0.11040
    . [7,]  1 7.03    0 8.720e-04 2.336 48.81 0.09344
    . [8,]  1 9.05    0 7.723e-05 1.956 49.00 0.07825

Quick sensitivity analysis
==========================

``` r
mod <- mrgsolve:::house()
```

Use the `knobs` function

``` r
out <- mod %>% 
  update(end=630,delta=0.1) %>% 
  knobs(VC=c(10,30,100),amt=1000,ii=12, addl=100, cmt=2)
```

``` r
plot(out,CP~., auto.key=list(columns=3))
```

<img src="img/howdo-unnamed-chunk-45-1.png" style="display: block; margin: auto;" />

Manipulate the value of parameters in the simulation
====================================================

In an earlier section, we saw how to manipulate the parameter list through the `param` function. A more efficient way of doing this for several parameters is by attaching parameters to a data set. This is a similar concept to doing two-stage PK/PD analysis where a PK model is fit and the post-hoc PK parameter estimates are added to the data set to simulate PK when fitting the PD data. `mrgsolve` does not optimize anything, but the concept is similar.

Parameters may be attached to `data` data sets or `idata` data sets.

Passing individual level parameters into the problem
----------------------------------------------------

See help topic `?exdatasets` for example data sets.

`idata` is a data set of individual-level data. The data set is one `ID` per row and must include an `ID` column with unique `ID`s.

Load an example `idata` data set

``` r
data(exidata)
```

``` r
exidata
```

    .    ID    CL    VC     KA  KOUT  IC50 FOO
    . 1   1 1.050 47.80 0.8390 2.450 1.280   4
    . 2   2 0.730 30.10 0.0684 2.510 1.840   6
    . 3   3 2.820 23.80 0.1180 3.880 2.480   5
    . 4   4 0.552 26.30 0.4950 1.180 0.977   2
    . 5   5 0.483  4.36 0.1220 2.350 0.483  10
    . 6   6 3.620 39.80 0.1260 1.890 4.240   1
    . 7   7 0.395 12.10 0.0317 1.250 0.802   8
    . 8   8 1.440 31.20 0.0931 4.030 1.310   7
    . 9   9 2.570 18.20 0.0570 0.862 1.950   3
    . 10 10 2.000  6.51 0.1540 3.220 0.699   9

Notice the required `ID` column. Also, notice that `CL`, `VC`, and `KA` are columns in the data set. These names also appear in `$PARAM`. When `mrgsolve` starts to simulate each `ID` in `exidata`, `CL`, `VC` and `KA` will get updated to that value in `exidata`.

Pass the data set in with the `idata_set` function

``` r
out <- mod %>% idata_set(exidata) %>% init(GUT=100) %>% mrgsim(end=72)
```

All 10 subjects in `exidata` show up in the simulation

``` r
plot(out)
```

<img src="img/howdo-unnamed-chunk-49-1.png" style="display: block; margin: auto;" />

If we pass in the events object with and `idata` data set, those events are implemented in every `ID` in `idata`

``` r
out <- mod %>% idata_set(exidata) %>% ev(amt=100,ii=24, addl=5) %>% mrgsim(end=240)
```

``` r
plot(out, CP+RESP~.)
```

<img src="img/howdo-unnamed-chunk-51-1.png" style="display: block; margin: auto;" />

Pass in parameters on the data set
----------------------------------

Here is a full data set with parameters attached

``` r
data(extran3)
```

``` r
head(extran3)
```

    .   ID time cmt evid  amt addl ii rate   CL   VC    KA
    . 1  1    0   1    1 1000    3 24    0 1.05 47.8 0.839
    . 2  1    0   0    0    0    0  0    0 1.05 47.8 0.839
    . 3  1    1   0    0    0    0  0    0 1.05 47.8 0.839
    . 4  1    2   0    0    0    0  0    0 1.05 47.8 0.839
    . 5  1    3   0    0    0    0  0    0 1.05 47.8 0.839
    . 6  1    4   0    0    0    0  0    0 1.05 47.8 0.839

It is certainly possible to take the approach to simulate and it may be necessary to implement your desired simulation.

``` r
mod %>% data_set(extran3) %>% mrgsim %>% plot
```

<img src="img/howdo-unnamed-chunk-54-1.png" style="display: block; margin: auto;" />

However, note that we developed `idata` data sets and data sets without the need to include observation records to ease the data assembly burden in case your simulation can be accommodated using the convenience features.

Parameter update hierarchy
--------------------------

So far, we have a bunch of ways to get parameters into the problem:

1.  Through parameter declaration in `$PARAM` and the default value assigned there
2.  Through `idata` data sets
3.  Through the `data` data set

This is the order that `mrgsolve` implements the parameter updates: the default value assigned in `$PARAM` is in effect until the parameter is updated through the data sets. `idata` updates are implemented and will overide the default value from `$PARAM` at the start of each `ID` in the simulation. Then, parameters that are attached to the `data`set will get updated as `mrgsolve` integrates from record to record through the data set. So, parameters specified in the `data`set get the final say over other updates or initial declaration. Also, note that it is not necessary to update at all if a parameter applies to all `ID`s at all times.

Copy input data set columns into simulated output
-------------------------------------------------

Let's simulate with `exidata` and tell `mrgsolve` to copy the `FOO` column into the simulated output Use the `carry.out` function and name data set items to include in simulated output. Note that `amt`, `rate`, `cmt`, `ii`, `addl`, `ss` are always available for `carry.out`, regardless of whether or not they appear in the data set.

``` r
out <- mod %>% 
  carry.out(evid,amt,FOO) %>%
  idata_set(exidata) %>% 
  ev(amt=300, ii=12, addl=9) %>%
  mrgsim(end=120, Req="RESP,CP")
```

``` r
out
```

    . Model:  housemodel.cpp 
    . Dim:    4820 x 7 
    . Time:   0 to 120 
    . ID:     10 
    .      ID time evid amt FOO  RESP    CP
    . [1,]  1 0.00    0   0   4 40.82 0.000
    . [2,]  1 0.00    1 300   4 40.82 0.000
    . [3,]  1 0.25    0   0   4 34.78 1.184
    . [4,]  1 0.50    0   0   4 26.88 2.138
    . [5,]  1 0.75    0   0   4 20.80 2.905
    . [6,]  1 1.00    0   0   4 16.56 3.520
    . [7,]  1 1.25    0   0   4 13.69 4.012
    . [8,]  1 1.50    0   0   4 11.76 4.405

``` r
plot(out, CP~time|factor(FOO), scales="same")
```

<img src="img/howdo-unnamed-chunk-57-1.png" style="display: block; margin: auto;" />

Here is one way to do sensitivity analysis on `CL` and `VC`

``` r
idata <- expand.idata(CL=seq(0.5,2,0.5), VC=seq(10,50,10))
```

``` r
mod %>% idata_set(idata) %>% 
  ev(amt=300, ii=24, addl=9) %>% 
  carry.out(CL,VC) %>%
  mrgsim(end=120) %>% 
  plot(.,CP~time|factor(VC), groups=CL,scales="same")
```

<img src="img/howdo-unnamed-chunk-59-1.png" style="display: block; margin: auto;" />

Do simulations with more complexity
===================================

Simulate from a data set
------------------------

There are many ways to create a data frame of interventions to guide simulation from `mrgsolve`. A quick way to do it is with `expand.ev`.

``` r
data <- expand.ev(amt=c(100,300,500), rate=60, ii=24, addl=2)
```

``` r
data
```

    .   ID amt rate ii addl evid cmt time
    . 1  1 100   60 24    2    1   1    0
    . 2  2 300   60 24    2    1   1    0
    . 3  3 500   60 24    2    1   1    0

This will allow simulation of 100, 300 and 500 mg infusions over 1 hour every 24 hours x 3 doses.

Pass this data frame to the simulation with `data_set`

``` r
out <- mod %>%
  data_set(data) %>% Req(CP,RESP) %>%
  update(end=96, delta=0.1) %>%
  mrgsim
```

``` r
plot(out)
```

<img src="img/howdo-unnamed-chunk-63-1.png" style="display: block; margin: auto;" />

Do population simulation
------------------------

``` r
pop <- '
$PARAM  KA = 0.5, TVCL = 1, TVVC = 30, WT=70
$CMT GUT CENT
$SET end=36, delta=0.5

$MAIN
double CLi = exp(log(TVCL) + 0.75*log(WT/70) + ETA(1));
double VCi = exp(log(TVVC) +      log(WT/70) + ETA(2));

$ODE
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CLi/VCi)*CENT;

$OMEGA 0 0

$SIGMA 0

$TABLE
double IPRED = CENT/VCi;
double DV = IPRED*exp(EPS(1));
double ETA1 = ETA(1);

$CAPTURE CLi VCi IPRED DV ETA1
'
```

``` r
mod <- mread("popExample",tempdir(),pop)
```

``` r
see(mod)
```

    . 
    . Model file:  popExample.cpp 
    .  
    .  $PARAM  KA = 0.5, TVCL = 1, TVVC = 30, WT=70
    .  $CMT GUT CENT
    .  $SET end=36, delta=0.5
    .  
    .  $MAIN
    .  double CLi = exp(log(TVCL) + 0.75*log(WT/70) + ETA(1));
    .  double VCi = exp(log(TVVC) +      log(WT/70) + ETA(2));
    .  
    .  $ODE
    .  dxdt_GUT = -KA*GUT;
    .  dxdt_CENT = KA*GUT - (CLi/VCi)*CENT;
    .  
    .  $OMEGA 0 0
    .  
    .  $SIGMA 0
    .  
    .  $TABLE
    .  double IPRED = CENT/VCi;
    .  double DV = IPRED*exp(EPS(1));
    .  double ETA1 = ETA(1);
    .  
    .  $CAPTURE CLi VCi IPRED DV ETA1
    . 

ETAs are 0 because we haven't set $OMEGA yet

``` r
mod %>% ev(amt=100) %>% mrgsim
```

    . Model:  popExample.cpp 
    . Dim:    74 x 9 
    . Time:   0 to 36 
    . ID:     1 
    .      ID time    GUT  CENT CLi VCi IPRED    DV ETA1
    . [1,]  1  0.0   0.00  0.00   1  30 0.000 0.000    0
    . [2,]  1  0.0 100.00  0.00   1  30 0.000 0.000    0
    . [3,]  1  0.5  77.88 21.93   1  30 0.731 0.731    0
    . [4,]  1  1.0  60.65 38.64   1  30 1.288 1.288    0
    . [5,]  1  1.5  47.24 51.31   1  30 1.710 1.710    0
    . [6,]  1  2.0  36.79 60.82   1  30 2.027 2.027    0
    . [7,]  1  2.5  28.65 67.88   1  30 2.263 2.263    0
    . [8,]  1  3.0  22.31 73.04   1  30 2.435 2.435    0

Add a correlation matrix to the model object. The matrix must be 2x2 (as we coded in the control stream) or an error will result.

``` r
out <- mod %>% ev(amt=100) %>% omat(cmat(0.1, 0.7,0.3)) %>% mrgsim(nid=12)
```

``` r
plot(out)
```

<img src="img/howdo-unnamed-chunk-69-1.png" style="display: block; margin: auto;" />

`cmat` gave us a correlation of 0.7 between *η*<sub>*C**L*</sub> and *η*<sub>*V**C*</sub>

``` r
omat(out)
```

    . $...
    .          [,1]      [,2]
    . 1:  0.1000000 0.1212436
    . 2:  0.1212436 0.3000000

``` r
cov2cor(as.matrix(omat(out)))
```

    .     [,1] [,2]
    . 1:   1.0  0.7
    . 2:   0.7  1.0

Make the change persistent

``` r
omat(mod)
```

    . $...
    .     [,1] [,2]
    . 1:     0    0
    . 2:     0    0

``` r
mod <- mod %>% omat(cmat(0.1, 0.7, 0.3))
omat(mod)
```

    . $...
    .          [,1]      [,2]
    . 1:  0.1000000 0.1212436
    . 2:  0.1212436 0.3000000

Do sensitivity analysis
-----------------------

Since `WT` is a "parameter", we can do sensitivity analysis using `knobs`

First, drop `$OMEGA` and `$SIGMA` from the model. This can't be undone without recompiling the model

``` r
mod <- mod %>% drop.re()
```

``` r
revar(mod)
```

    . $omega
    . No matrices found
    . 
    . $sigma
    . No matrices found

Knobs creates a series of runs consisting of all combinations of parameters that were passed to knobs.

``` r
out <- mod %>% 
  ev(amt=300, ii=12, addl=19) %>%
  knobs(WT=seq(40,140,10), TVVC=seq(10,40,10),TVCL=c(0.9,1,1.25), end=240)
```

``` r
filter(out, WT==70)
```

    . # A tibble: 5,772 x 12
    .       ID  time       GUT      CENT   CLi   VCi     IPRED        DV  ETA1
    .    <dbl> <dbl>     <dbl>     <dbl> <dbl> <dbl>     <dbl>     <dbl> <dbl>
    .  1     4   0.0 300.00000   0.00000   0.9    10  0.000000  0.000000     0
    .  2     4   0.5 233.64023  64.82806   0.9    10  6.482806  6.482806     0
    .  3     4   1.0 181.95920 112.46361   0.9    10 11.246361 11.246361     0
    .  4     4   1.5 141.70997 146.83513   0.9    10 14.683513 14.683513     0
    .  5     4   2.0 110.36383 170.99662   0.9    10 17.099662 17.099662     0
    .  6     4   2.5  85.95144 187.32125   0.9    10 18.732125 18.732125     0
    .  7     4   3.0  66.93905 197.65220   0.9    10 19.765220 19.765220     0
    .  8     4   3.5  52.13218 203.42010   0.9    10 20.342010 20.342010     0
    .  9     4   4.0  40.60058 205.73453   0.9    10 20.573453 20.573453     0
    . 10     4   4.5  31.61977 205.45521   0.9    10 20.545521 20.545521     0
    . # ... with 5,762 more rows, and 3 more variables: WT <dbl>, TVVC <dbl>,
    . #   TVCL <dbl>

Changes in trough concentration at day 10 with weight, `TVCL`, and `TVVC`

``` r
out %>% as.tbl %>% filter(time==240) %>%
  ggplot(data=., aes(x=WT, y=IPRED, col=factor(TVVC))) + 
  geom_point() + geom_line() + facet_grid(~TVCL) +
  scale_x_continuous(breaks=unique(out$WT)) + xlab("Cmin")
```

<img src="img/howdo-unnamed-chunk-77-1.png" style="display: block; margin: auto;" />

Session Info
============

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
    . [1] stats     graphics  grDevices utils     datasets  methods   base     
    . 
    . other attached packages:
    . [1] bindrcpp_0.2        magrittr_1.5        mrgsolve_0.8.6.9000
    . [4] dplyr_0.7.1         ggplot2_2.2.1       knitr_1.16         
    . [7] lattice_0.20-35    
    . 
    . loaded via a namespace (and not attached):
    .  [1] Rcpp_0.12.12              bindr_0.1                
    .  [3] munsell_0.4.3             colorspace_1.3-2         
    .  [5] R6_2.2.2                  RcppArmadillo_0.7.900.2.0
    .  [7] rlang_0.1.1               stringr_1.2.0            
    .  [9] plyr_1.8.4                tools_3.4.1              
    . [11] grid_3.4.1                gtable_0.2.0             
    . [13] htmltools_0.3.6           yaml_2.1.14              
    . [15] lazyeval_0.2.0            rprojroot_1.2            
    . [17] digest_0.6.12             assertthat_0.2.0         
    . [19] tibble_1.3.3              reshape2_1.4.2           
    . [21] glue_1.1.1                evaluate_0.10.1          
    . [23] rmarkdown_1.6             labeling_0.3             
    . [25] stringi_1.1.5             compiler_3.4.1           
    . [27] scales_0.4.1              backports_1.1.0          
    . [29] pkgconfig_2.0.1

``` r
date()
```

    . [1] "Wed Jul 26 15:34:49 2017"

<hr>
<center>
© 2016 Metrum Research Group, LLC<br><a href="http://www.metrumrg.com">www.metrumrg.com</a>
</center>
