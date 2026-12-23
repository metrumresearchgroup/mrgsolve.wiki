The matrix exponential in mrgsolve
================

``` r
library(mrgsolve)
```

# The matrix exponential in mrgsolve

Suppose an oral dose passes through a transit compartment before it
reaches the central compartment. We want to follow the amount at each
step and calculate the area under the concentration-time curve (AUC).

With `$PLUGIN k2expm`, we can describe the transfers with rate constants
and let mrgsolve solve the resulting linear system with the matrix
exponential. We only need to write one equation ourselves, for AUC.

``` r
code <- '
$PLUGIN k2expm

$PARAM KA = 1, KTR = 0.5, CL = 1, V = 20

$CMT GUT TRANSIT CENT AUC

$MAIN
double K12 = KA;
double K23 = KTR;
double K30 = CL/V;

$ODE
if(SS_ADVANCE) dxdt_AUC = 0; else dxdt_AUC = CENT/V;

$TABLE
double CP = CENT/V;

$CAPTURE CP
'

mod <- mcode("expm-transit", code)

solver(mod)
```

    . [1] "expm"

## Reading the rate constants

Number the compartments in the order they appear in `$CMT`, starting
at 1. The first index tells us where drug comes from and the second
tells us where it goes. Zero means drug leaves the system.

| Rate constant | Transfer                   | Amount transferred per unit time |
|---------------|----------------------------|----------------------------------|
| `K12`         | GUT to TRANSIT             | `KA * GUT`                       |
| `K23`         | TRANSIT to CENT            | `KTR * TRANSIT`                  |
| `K30`         | CENT to outside the system | `(CL/V) * CENT`                  |

For example, mrgsolve subtracts `K23 * TRANSIT` from the rate of change
of `TRANSIT` and adds it to the rate of change of `CENT`. The equations
generated from the three rate constants are

``` cpp
dxdt_GUT     = -K12 * GUT;
dxdt_TRANSIT =  K12 * GUT - K23 * TRANSIT;
dxdt_CENT    =  K23 * TRANSIT - K30 * CENT;
```

AUC accumulates concentration without removing drug from `CENT`. That’s
why we give it its own equation in `$ODE`.

## Where can I define rate constants?

Both `k2expm` and `k2ode` look for rate constant names in the model
parameters and in variables that mrgsolve finds when it reads the model
code. You can mix sources in the same model.

- Use `$PARAM` for a rate you want to supply directly. You can change it
  with `param()` or a matching column in `idata` or `data`.
- Use `$MAIN` for a rate calculated from other quantities, such as
  individual clearance and volume. Declare it with `double`, or use
  `$PLUGIN autodec` to declare it automatically.
- Use `$GLOBAL` for a macro such as `#define K23 0.5`. You can also
  initialize a rate once per simulation in `$PREAMBLE`.

Here is the same transit model with one rate from each of `$PARAM`,
`$GLOBAL` and `$MAIN`. We’ll leave off AUC for this example.

``` r
mixed <- mcode("expm-rates", '
$PLUGIN k2expm
$CMT GUT TRANSIT CENT

$PARAM K12 = 1, CL = 1, V = 20

$GLOBAL
#define K23 0.5

$MAIN
double K30 = CL/V;
')
```

Give two individuals different absorption rates. The `K12` column
updates the parameter directly. To change `K30`, supply `CL` or `V` and
let `$MAIN` calculate the rate.

``` r
subjects <- data.frame(ID = 1:2, K12 = c(1, 0.5))

dose_by_id <- ev(amt = 100, ID = 1:2)

mrgsim(mixed, data = as.data.frame(dose_by_id), idata = subjects,
        end = 2, delta = 2, output = "df")
```

    .   ID time       GUT  TRANSIT     CENT
    . 1  1    0   0.00000  0.00000  0.00000
    . 2  1    0 100.00000  0.00000  0.00000
    . 3  1    2  13.53353 46.50883 38.32377
    . 4  2    0   0.00000  0.00000  0.00000
    . 5  2    0 100.00000  0.00000  0.00000
    . 6  2    2  36.78794 36.78794 25.41561

The generated equations run before your own `$ODE` code. Defining a rate
in `$ODE`, `$TABLE` or `$EVENT` is too late for those equations. Move
the calculation to `$MAIN` so the value is ready when needed.

## Give a single dose

``` r
dose <- ev(amt = 100, cmt = 1)

out <- mrgsim(mod, dose, end = 12, delta = 2)

out
```

    . Model:  expm-transit 
    . Dim:    8 x 7 
    . Time:   0 to 12 
    . ID:     1 
    .     ID time       GUT TRANSIT  CENT    AUC    CP
    . 1:   1    0 0.000e+00  0.0000  0.00  0.000 0.000
    . 2:   1    0 1.000e+02  0.0000  0.00  0.000 0.000
    . 3:   1    2 1.353e+01 46.5088 38.32  1.634 1.916
    . 4:   1    4 1.832e+00 23.4039 67.61  7.153 3.381
    . 5:   1    6 2.479e-01  9.4617 75.84 14.448 3.792
    . 6:   1    8 3.355e-02  3.5960 74.37 22.005 3.718
    . 7:   1   10 4.540e-03  1.3385 69.45 29.210 3.472
    . 8:   1   12 6.144e-04  0.4945 63.64 35.867 3.182

There is a simple check on the result. The only way drug leaves this
model is through clearance, so the amount eliminated by any time is
`CL * AUC`. With `CL = 1`, adding that amount to the drug remaining in
the three compartments should recover the dose.

``` r
with(as.data.frame(out), GUT + TRANSIT + CENT + AUC)
```

    . [1]   0 100 100 100 100 100 100 100

The first row is the pre-dose observation at time zero.

## What does the matrix exponential do?

For one compartment with elimination rate constant `k`, the fraction
remaining after an interval of length `h` is `exp(-k * h)`. For several
compartments, the rate constants form a matrix. Here is that matrix for
our model, including the AUC equation during a regular simulation. Each
row gives the coefficients for one derivative.

``` text
             GUT    TRANSIT    CENT    AUC
GUT         -K12       0         0      0
TRANSIT      K12      -K23       0      0
CENT          0        K23      -K30    0
AUC           0         0        1/V     0
```

Call this matrix `A` and the column of compartment values `y`. With no
input during the interval, the solution is

`y(t + h) = expm(A * h) %*% y(t)`

Here `%*%` denotes matrix multiplication. The exponential acts on the
whole matrix. This gives the solution directly at the next time, up to
numerical roundoff and approximation of the matrix exponential. There
are no intermediate ODE steps to control with `rtol` or `atol`.

mrgsolve evaluates the derivatives with all compartments at zero and
then with each compartment set to one in turn. Subtracting the
zero-state result gives each column of `A`. This includes equations we
wrote in `$ODE`. The solver repeats this calculation at each advance and
can reuse a matrix decomposition when the matrix stays the same.

## Infusions and steady state

An infusion adds a constant input while the pump is on. The solver
includes that input in the solution for each interval. Here we bypass
the gut and infuse 100 units into `CENT` over two hours.

``` r
inf <- ev(amt = 100, rate = 50, cmt = 3)

mrgsim(mod, inf, end = 6, delta = 1)
```

    . Model:  expm-transit 
    . Dim:    8 x 7 
    . Time:   0 to 6 
    . ID:     1 
    .     ID time GUT TRANSIT  CENT    AUC    CP
    . 1:   1    0   0       0  0.00  0.000 0.000
    . 2:   1    0   0       0  0.00  0.000 0.000
    . 3:   1    1   0       0 48.77  1.229 2.439
    . 4:   1    2   0       0 95.16  4.837 4.758
    . 5:   1    3   0       0 90.52  9.479 4.526
    . 6:   1    4   0       0 86.11 13.893 4.305
    . 7:   1    5   0       0 81.91 18.093 4.095
    . 8:   1    6   0       0 77.91 22.087 3.896

Now give the oral dose every 12 hours at steady state. AUC keeps
increasing with every dose, so we hold it fixed while mrgsolve finds
steady state (`SS_ADVANCE`). When the simulation starts, AUC accumulates
from zero. Over one full dosing interval we expect an AUC of
`dose / CL`, or 100.

``` r
ss <- ev(amt = 100, ii = 12, ss = 1)

mrgsim(mod, ss, end = 12, delta = 3)
```

    . Model:  expm-transit 
    . Dim:    6 x 7 
    . Time:   0 to 12 
    . ID:     1 
    .     ID time       GUT TRANSIT  CENT    AUC    CP
    . 1:   1    0 0.000e+00  0.0000   0.0   0.00 0.000
    . 2:   1    0 1.000e+02  0.4958 141.7   0.00 7.086
    . 3:   1    3 4.979e+00 34.7794 178.6  23.80 8.932
    . 4:   1    6 2.479e-01  9.4864 181.2  51.27 9.060
    . 5:   1    9 1.234e-02  2.2026 162.8  77.17 8.141
    . 6:   1   12 6.144e-04  0.4958 141.7 100.00 7.086

## Compare with an ODE solver

To check the same dose with `lsoda`, change the solver for one run. We
tighten the ODE tolerances here for the comparison.

``` r
ref <- mrgsim(mod, dose, end = 12, delta = 2, solver = "lsoda",
               rtol = 1e-10, atol = 1e-12)

max(abs(out$CP - ref$CP))
```

    . [1] 3.488543e-12

``` r
solver(mod)
```

    . [1] "expm"

To keep the change for subsequent runs, save the updated model. We can
switch back without compiling again.

``` r
mod_ode <- solver(mod, "lsoda")

solver(mod_ode)
```

    . [1] "lsoda"

``` r
mod_exp <- solver(mod_ode, "expm")

solver(mod_exp)
```

    . [1] "expm"

A linear model written with `$PLUGIN k2ode` can also use
`solver = "expm"`. For a model written with `$ODE` alone, selecting
`"expm"` requires first converting the model to use one of the two
plugins. See [Choosing a solver](solvers) for the other options.

## When can I use it?

The derivatives must be linear in the compartments, with an optional
constant input. The coefficients and input must stay constant between
records. For example, clearance can differ by ID or change at a
covariate record. A clearance that varies continuously with time within
an interval calls for an ODE solver.

Saturable elimination such as `VMAX * CP / (KM + CP)` is nonlinear. Use
an ODE solver for that model. mrgsolve checks for nonlinearity and can
stop with an error, but the check cannot detect every violation of these
assumptions.
