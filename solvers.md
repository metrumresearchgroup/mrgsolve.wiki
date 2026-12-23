Choosing a solver in mrgsolve
================

``` r
library(mrgsolve)
library(dplyr)
```

# Choosing a solver in mrgsolve

A model’s structure should not force you onto the slowest way of solving
it. mrgsolve has several ways to advance a model through time and you
can change between them with a small edit to the model or a single
argument to `mrgsim()`.

| Method | How you ask for it | Good for |
|----|----|----|
| `lsoda` (default) | nothing | general ODE models, including stiff ones |
| `tsit`, `vern` | `solver =` | non-stiff ODE models |
| Closed form | `$PKMODEL` | 1-, 2-, 3-compartment PK, with optional `auc = TRUE` |
| Matrix exponential (`expm`) | `$PLUGIN lincmt` | any linear compartment model |

This page walks through the syntax for each. There are no timings or
accuracy comparisons here; the point is to show what is available and
how to switch.

# ODE solvers: `lsoda`, `tsit` and `vern`

Models written with `$ODE` use `lsoda` unless you say otherwise. `tsit`
(Tsitouras 5(4)) and `vern` (Verner 7(6)) are explicit Runge-Kutta
solvers that work well for non-stiff problems.

Start with a model from the model library

``` r
mod <- modlib("pk2cmt", quiet = TRUE)
```

`solver()` with one argument reports the current solver

``` r
solver(mod)
```

    . [1] "lsoda"

With a second argument it returns an updated model

``` r
mod_tsit <- solver(mod, "tsit")

solver(mod_tsit)
```

    . [1] "tsit"

`update()` does the same thing

``` r
mod_vern <- update(mod, solver = "vern")

solver(mod_vern)
```

    . [1] "vern"

The solver is shown when you print the model (see the last line of the
output below)

``` r
mod_tsit
```

    . 
    . 
    . ----------------  source: pk2cmt.cpp  ----------------
    . 
    .   project: /private/tmp/cla...gsolve/models
    .   shared object: pk2cmt-so-1dfb1a5aa71c 
    . 
    .   time:          start: 0 end: 24 delta: 1
    .                  add: <none>
    .   compartments:  EV CENT PERIPH EV2 [4]
    .   parameters:    CL V2 Q V3 KA KA2 VMAX KM [8]
    .   captures:      CP [1]
    .   omega:         0x0 
    .   sigma:         0x0 
    . 
    .   tsit:          rtol: 1e-08 atol: 1e-08 itol: 1 (scalar)
    . ------------------------------------------------------

You can also pick the solver for a single run, without changing the
model

``` r
dose <- ev(amt = 100, ii = 12, addl = 3)

out <- mrgsim(mod, dose, end = 48, delta = 12, solver = "vern")

out
```

    . Model:  pk2cmt 
    . Dim:    6 x 7 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        EV   CENT PERIPH EV2    CP
    . 1:   1    0 0.000e+00   0.00   0.00   0 0.000
    . 2:   1    0 1.000e+02   0.00   0.00   0 0.000
    . 3:   1   12 1.000e+02  42.91  23.55   0 2.145
    . 4:   1   24 1.000e+02  71.47  40.45   0 3.574
    . 5:   1   36 1.000e+02  91.05  52.06   0 4.553
    . 6:   1   48 6.144e-04 104.49  60.03   0 5.224

The solver can also be set in the model file with `$SET`

``` r
code <- '
$PARAM CL = 1, V = 20, KA = 1
$CMT DEPOT CENT
$ODE
dxdt_DEPOT = -KA * DEPOT;
dxdt_CENT  =  KA * DEPOT - (CL/V) * CENT;
$SET solver = "tsit"
$TABLE double CP = CENT/V;
$CAPTURE CP
'

mod <- mcode("solver-set", code)

solver(mod)
```

    . [1] "tsit"

`rtol` and `atol` still apply to the ODE solvers

``` r
out <- mrgsim(mod, dose, end = 48, delta = 12, rtol = 1e-8, atol = 1e-10)

out
```

    . Model:  solver-set 
    . Dim:    6 x 5 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time     DEPOT   CENT    CP
    . 1:   1    0 0.000e+00   0.00 0.000
    . 2:   1    0 1.000e+02   0.00 0.000
    . 3:   1   12 1.000e+02  57.77 2.888
    . 4:   1   24 1.000e+02  89.47 4.474
    . 5:   1   36 1.000e+02 106.87 5.344
    . 6:   1   48 6.144e-04 116.42 5.821

# Closed-form models with `$PKMODEL`

For one-, two- and three-compartment PK models, `$PKMODEL` uses an
analytical solution and no ODE solver at all. Here is a two-compartment
model with first-order absorption

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4
$TABLE double CP = A2/V2;
$CAPTURE CP
'

mod <- mcode("pk2", code)

mrgsim(mod, dose, end = 48, delta = 12)
```

    . Model:  pk2 
    . Dim:    6 x 6 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        A1     A2    A3    CP
    . 1:   1    0 0.000e+00   0.00  0.00 0.000
    . 2:   1    0 1.000e+02   0.00  0.00 0.000
    . 3:   1   12 1.000e+02  42.91 23.55 2.145
    . 4:   1   24 1.000e+02  71.47 40.45 3.574
    . 5:   1   36 1.000e+02  91.05 52.06 4.553
    . 6:   1   48 6.144e-04 104.49 60.03 5.224

The compartments are named `A1`, `A2`, `A3` automatically.

## Adding AUC: `auc = TRUE`

Cumulative AUC of the central concentration (central amount divided by
the central volume) is one argument away. An extra compartment named
`AUC` is added after the PK compartments

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4, auc = TRUE
$TABLE double CP = A2/V2;
$CAPTURE CP
'

mod <- mcode("pk2-auc", code)

names(init(mod))
```

    . [1] "A1"  "A2"  "A3"  "AUC"

``` r
mrgsim(mod, dose, end = 48, delta = 12)
```

    . Model:  pk2-auc 
    . Dim:    6 x 7 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        A1     A2    A3    AUC    CP
    . 1:   1    0 0.000e+00   0.00  0.00   0.00 0.000
    . 2:   1    0 1.000e+02   0.00  0.00   0.00 0.000
    . 3:   1   12 1.000e+02  42.91 23.55  33.54 2.145
    . 4:   1   24 1.000e+02  71.47 40.45  88.08 3.574
    . 5:   1   36 1.000e+02  91.05 52.06 156.89 4.553
    . 6:   1   48 6.144e-04 104.49 60.03 235.48 5.224

Nothing else changes: the model is still solved in closed form, the
other compartments are exactly what they were without AUC, and a model
that does not ask for AUC does not pay for it.

Before this was available, getting AUC meant rewriting the model with
`$ODE` and an extra `dxdt_AUC` equation. That still works, and is what
you’d do for a model that is not linear, but you don’t need it for a
standard PK model.

## Other ways to write the same thing

`ncmt` and `depot` instead of `advan`

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL ncmt = 2, depot = TRUE, auc = TRUE
'

mod <- mcode("pk2-auc-ncmt", code)

names(init(mod))
```

    . [1] "A1"  "A2"  "A3"  "AUC"

Your own compartment names; list only the PK compartments with `cmt` and
`AUC` is appended

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL ncmt = 2, depot = TRUE, cmt = "GUT CENT PERIPH", auc = TRUE
'

mod <- mcode("pk2-auc-cmt", code)

names(init(mod))
```

    . [1] "GUT"    "CENT"   "PERIPH" "AUC"

If you declare compartments with `$CMT`, the last one is the AUC
compartment (and it can have any name)

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$CMT GUT CENT PERIPH AUCC
$PKMODEL advan = 4, auc = TRUE
'

mod <- mcode("pk2-auc-cmt2", code)

names(init(mod))
```

    . [1] "GUT"    "CENT"   "PERIPH" "AUCC"

One- and three-compartment models work the same way

``` r
code <- '
$PARAM CL = 1, V2 = 20, Q3 = 2, V3 = 10, Q4 = 0.5, V4 = 50, KA = 1
$PKMODEL advan = 12, auc = TRUE
'

mod3 <- mcode("pk3-auc", code)

names(init(mod3))
```

    . [1] "A1"  "A2"  "A3"  "A4"  "AUC"

``` r
mrgsim(mod3, dose, end = 48, delta = 12)
```

    . Model:  pk3-auc 
    . Dim:    6 x 7 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        A1    A2    A3    A4    AUC
    . 1:   1    0 0.000e+00  0.00  0.00  0.00   0.00
    . 2:   1    0 1.000e+02  0.00  0.00  0.00   0.00
    . 3:   1   12 1.000e+02 34.90 20.52 14.23  30.35
    . 4:   1   24 1.000e+02 55.45 33.41 34.38  76.77
    . 5:   1   36 1.000e+02 68.57 41.47 56.88 133.07
    . 6:   1   48 6.144e-04 77.47 46.78 79.89 195.86

## AUC with infusions and at steady state

Infusions and doses at any record are handled

``` r
mod <- mcode("pk2-auc-inf", '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4, auc = TRUE
')

inf <- ev(amt = 100, cmt = 2, rate = 50) + ev(amt = 100, cmt = 2, time = 24)

mrgsim(mod, inf, end = 48, delta = 8)
```

    . Model:  pk2-auc-inf 
    . Dim:    9 x 6 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time A1     A2    A3    AUC
    . 1:   1    0  0   0.00  0.00   0.00
    . 2:   1    0  0   0.00  0.00   0.00
    . 3:   1    8  0  51.65 24.15  24.21
    . 4:   1   16  0  37.02 21.45  41.53
    . 5:   1   24  0  28.55 16.89  54.55
    . 6:   1   24  0 128.55 16.89  54.55
    . 7:   1   32  0  71.09 37.52  91.39
    . 8:   1   40  0  53.04 31.10 115.86

When a dose is given at steady state (`ss = 1`), the `AUC` compartment
is not accumulated while the system is advanced to steady state. It
starts at zero, so the AUC after one dosing interval is the interval
AUC, which at steady state is `dose / CL`

``` r
ss <- ev(amt = 100, ii = 12, ss = 1)

mrgsim(mod, ss, end = 24, delta = 12)
```

    . Model:  pk2-auc-inf 
    . Dim:    4 x 6 
    . Time:   0 to 24 
    . ID:     1 
    .     ID time        A1     A2    A3   AUC
    . 1:   1    0 0.000e+00   0.00  0.00   0.0
    . 2:   1    0 1.000e+02 133.86 77.45   0.0
    . 3:   1   12 6.144e-04 133.86 77.45 100.0
    . 4:   1   24 3.775e-09  90.95 53.90 166.5

# Linear compartment models: `lincmt`

`$PKMODEL` covers the standard one-, two- and three-compartment models.
For other linear compartment models, write down the rate constants as
you would in NONMEM and let mrgsolve write the equations. `K12` is the
rate constant from compartment 1 to compartment 2 (by position in the
compartment list), and `K10` is elimination from compartment 1.

## `$PLUGIN lincmt`

The `lincmt` plugin turns the rate constants into a linear system and
solves it with a matrix exponential (`solver = "expm"`, like NONMEM’s
ADVAN5). Here is the same two-compartment model with a depot, plus an
`AUC` compartment

``` r
code <- '
$PLUGIN lincmt

$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1

$CMT EV CENT PERIPH AUC

$MAIN
double K12 = KA;      // EV -> CENT
double K20 = CL/V2;   // CENT -> out
double K23 = Q/V2;    // CENT -> PERIPH
double K32 = Q/V3;    // PERIPH -> CENT

$ODE
// compartments without rate constants go in $ODE; hold AUC at steady state
if(SS_ADVANCE) dxdt_AUC = 0; else dxdt_AUC = CENT/V2;

$TABLE double CP = CENT/V2;
$CAPTURE CP
'

mod <- mcode("lincmt-demo", code)

solver(mod)
```

    . [1] "expm"

``` r
mrgsim(mod, dose, end = 48, delta = 12)
```

    . Model:  lincmt-demo 
    . Dim:    6 x 7 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        EV   CENT PERIPH    AUC    CP
    . 1:   1    0 0.000e+00   0.00   0.00   0.00 0.000
    . 2:   1    0 1.000e+02   0.00   0.00   0.00 0.000
    . 3:   1   12 1.000e+02  42.91  23.55  33.54 2.145
    . 4:   1   24 1.000e+02  71.47  40.45  88.08 3.574
    . 5:   1   36 1.000e+02  91.05  52.06 156.89 4.553
    . 6:   1   48 6.144e-04 104.49  60.03 235.48 5.224

This model is in the model library as `pk2lin`

``` r
mod <- modlib("pk2lin", quiet = TRUE)

solver(mod)
```

    . [1] "expm"

## Switching a linear model between solvers

The same model can be solved with `expm` or with any of the ODE solvers.
You write the model once and choose the solver afterwards

``` r
mod_lsoda <- solver(mod, "lsoda")

solver(mod_lsoda)
```

    . [1] "lsoda"

``` r
mod_tsit <- solver(mod, "tsit")

solver(mod_tsit)
```

    . [1] "tsit"

``` r
mod_back <- solver(mod_lsoda, "expm")

solver(mod_back)
```

    . [1] "expm"

As with the ODE solvers you can do this for a single run

``` r
mrgsim(mod, dose, end = 48, delta = 12, solver = "lsoda")
```

    . Model:  pk2lin 
    . Dim:    6 x 7 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        EV   CENT PERIPH    AUC    CP
    . 1:   1    0 0.000e+00   0.00   0.00   0.00 0.000
    . 2:   1    0 1.000e+02   0.00   0.00   0.00 0.000
    . 3:   1   12 1.000e+02  42.91  23.55  33.54 2.145
    . 4:   1   24 1.000e+02  71.47  40.45  88.08 3.574
    . 5:   1   36 1.000e+02  91.05  52.06 156.89 4.553
    . 6:   1   48 6.144e-04 104.49  60.03 235.48 5.224

## Using an ODE solver with `lincmt`

The plugin writes `dxdt_` equations from the rate constants, so the same
model can use any of the ODE solvers. Choose the solver in `$SET` or
when you read the model

``` r
code <- '
$PLUGIN lincmt

$SET solver = "lsoda"

$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1

$CMT EV CENT PERIPH

$MAIN
double K12 = KA;
double K20 = CL/V2;
double K23 = Q/V2;
double K32 = Q/V3;
'

mod <- mcode("lincmt-demo", code)

solver(mod)
```

    . [1] "lsoda"

``` r
solver(mod, "expm") %>% solver()
```

    . [1] "expm"

Any `$ODE` code that you add follows the generated equations, so you can
add to them with `+=` or replace one with `=`. If that code makes the
model nonlinear (for example, saturable elimination added with `+=`),
use an ODE solver.

## Extra compartments in `$ODE`

Compartments that no rate constant touches can be linear functions of
the PK compartments and they still work with the matrix exponential.
Here is an effect compartment driven by the central concentration

``` r
code <- '
$PLUGIN lincmt

$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1, KEO = 0.2

$CMT EV CENT PERIPH EFF

$MAIN
double K12 = KA;
double K20 = CL/V2;
double K23 = Q/V2;
double K32 = Q/V3;

$ODE
dxdt_EFF = KEO * (CENT/V2) - KEO * EFF;
'

mod <- mcode("lincmt-eff", code)

mrgsim(mod, dose, end = 48, delta = 12)
```

    . Model:  lincmt-eff 
    . Dim:    6 x 6 
    . Time:   0 to 48 
    . ID:     1 
    .     ID time        EV   CENT PERIPH   EFF
    . 1:   1    0 0.000e+00   0.00   0.00 0.000
    . 2:   1    0 1.000e+02   0.00   0.00 0.000
    . 3:   1   12 1.000e+02  42.91  23.55 2.355
    . 4:   1   24 1.000e+02  71.47  40.45 4.045
    . 5:   1   36 1.000e+02  91.05  52.06 5.206
    . 6:   1   48 6.144e-04 104.49  60.03 6.003

# Limits of the matrix exponential

`expm` is only for linear systems, and it is only offered for models
that use `$PLUGIN lincmt`. Asking for it elsewhere is an error

``` r
mod <- modlib("pk2cmt", quiet = TRUE)

try(solver(mod, "expm"))
```

    . Error : solver = "expm" requires a linear model with $PLUGIN lincmt.

For a nonlinear model, write it with `$ODE` and use `lsoda`, `tsit` or
`vern`. For example, Michaelis-Menten elimination

``` r
code <- '
$PARAM VMAX = 10, KM = 2, V = 20
$CMT CENT
$ODE
dxdt_CENT = -VMAX * (CENT/V) / (KM + CENT/V);
'

mod <- mcode("mm", code)

mrgsim(mod, ev(amt = 100), end = 24, delta = 6, solver = "tsit")
```

    . Model:  mm 
    . Dim:    6 x 3 
    . Time:   0 to 24 
    . ID:     1 
    .     ID time    CENT
    . 1:   1    0   0.000
    . 2:   1    0 100.000
    . 3:   1    6  60.260
    . 4:   1   12  29.217
    . 5:   1   18  10.428
    . 6:   1   24   2.815

# Which should I use?

- Standard one-, two- or three-compartment PK, including AUC: `$PKMODEL`
  (add `auc = TRUE` if you want the AUC).
- A linear compartment model that isn’t one of those (more compartments,
  a different structure, an effect compartment): `$PLUGIN lincmt`.
- Nonlinear or anything else: `$ODE`; the default `lsoda` is a good
  choice, and for non-stiff problems try `solver = "tsit"` or `"vern"`.
- Not sure, or want to compare: write the linear model with `lincmt` and
  switch with `solver()`, or pass `solver =` to `mrgsim()`.
