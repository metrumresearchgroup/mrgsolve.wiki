The matrix exponential in mrgsolve
================

``` r
library(mrgsolve)
```

# The matrix exponential in mrgsolve

Suppose an oral dose passes through a transit compartment before it
reaches the central compartment. We want to follow the amount at each
step and calculate the area under the concentration-time curve (AUC).

With a `$LINCMT` block, we can describe the transfers with rate
constants and let mrgsolve solve the resulting linear system with the
matrix exponential. We only need to write one equation ourselves, for
AUC. The equations go in `$LINCMT`, where we would otherwise write
`$ODE`.

``` r
code <- '
$PARAM KA = 1, KTR = 0.5, CL = 1, V = 20

$CMT GUT TRANSIT CENT AUC

$MAIN
double K12 = KA;
double K23 = KTR;
double K30 = CL/V;

$LINCMT
// hold AUC when advancing to steady state
dxdt_AUC = SS_ADVANCE ? 0.0 : CENT/V;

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

(This is a simplified view; use `mod$lincmt` or `as.list(mod)$lincmt` to
see the exact code that mrgsolve generated.)

AUC accumulates concentration without removing drug from `CENT`. That’s
why we give it its own equation in `$LINCMT`. A compartment that has no
rate constants, like `AUC`, is generated as `dxdt_AUC = 0;`. The code in
`$LINCMT` follows the generated equations, so `dxdt_AUC = ...` replaces
the generated line, and `dxdt_CENT += ...` adds a term to a compartment
that does have rate constants.

A few rules for the names:

- The model needs at least one rate constant; `$LINCMT` without any is
  an error.
- The indices must be between 1 and the number of compartments (0 is
  allowed only as the second index), and the two indices can’t be the
  same.
- Two names can’t describe the same transfer (`K12` and `K1_2`).
- With 10 or more compartments, separate the indices with an underscore:
  `K1_12` is compartment 1 to 12 and `K10_0` is elimination from
  compartment 10. `K122` can’t be read uniquely, so it is an error in
  that case. The underscore form is also accepted in smaller models.

## Where can I define rate constants?

The `$LINCMT` block looks for rate constant names in the model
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
$CMT GUT TRANSIT CENT

$PARAM K12 = 1, CL = 1, V = 20

$GLOBAL
#define K23 0.5

$MAIN
double K30 = CL/V;

$LINCMT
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

The generated equations run before your own `$LINCMT` code. Defining a
rate in `$LINCMT`, `$TABLE` or `$EVENT` is too late for those equations,
so mrgsolve stops with an error that names the rate constant. Move the
calculation to `$MAIN` so the value is ready when needed.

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
wrote in `$LINCMT`. The solver repeats this calculation at each advance
and can reuse a matrix decomposition when the matrix stays the same. The
details are in the technical notes at the end.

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

`$LINCMT` selects `expm` by default. A `solver` you give in `$SET` or to
`mread()` takes precedence, so `$SET solver = "lsoda"` writes the model
for an ODE solver from the start. For a model written with `$ODE`,
selecting `"expm"` requires first converting the model to use `$LINCMT`;
`solver(mod, "expm")` is an error for any other model. The `rtol`,
`atol` and `maxsteps` settings don’t apply to `expm`. See [Choosing a
solver](solvers) for the other options.

## When can I use it?

The derivatives must be linear in the compartments, with an optional
constant input. The coefficients and input must stay constant between
records. For example, clearance can differ by ID or change at a
covariate record. A clearance that varies continuously with time within
an interval calls for an ODE solver.

Saturable elimination such as `VMAX * CP / (KM + CP)` is nonlinear.
Write that model with `$ODE` and use an ODE solver; keep the code in
`$LINCMT` linear. mrgsolve checks for nonlinearity and stops with an
error, but the check is a sample, not a proof, and it cannot detect
every violation of these assumptions. In particular, it does not detect
explicit dependence on time. A term like
`dxdt_A += -0.5 * SOLVERTIME * A` in `$LINCMT` is evaluated at the start
of each interval and held fixed over the interval, so the simulation
runs but the answer is wrong. For a model like that, use an ODE solver.

## Technical notes

This section describes what the solver does at each step. It isn’t
needed to use `$LINCMT`, but it explains the behavior and the limits
above.

### The linear system

Within an interval between two records, the model is

`dy/dt = A y + R`

where `y` is the vector of `n` compartment amounts, `A` is an `n x n`
matrix and `R` is a constant vector. `R` has two parts: the part that
comes from the model code (for example, a constant term written in
`$LINCMT`) and the infusion rates of any infusions that are on. Append a
constant element to the state and the system becomes homogeneous:

``` text
d/dt [ y ]   [ A  R ] [ y ]
     [ 1 ] = [ 0  0 ] [ 1 ]
```

so the state after an interval of length `h` is

`[y(t + h); 1] = expm([A R; 0 0] * h) %*% [y(t); 1]`

This is exact for any `A` (singular, repeated eigenvalues, complex
eigenvalues) and doesn’t need a separate formula for infusions. The
augmented matrix has size `n + 1`.

### Finding `A` and `R` from the model code

The solver doesn’t parse the equations. It calls the compiled derivative
function, which includes the generated equations and your `$LINCMT`
code, and reads the coefficients from its output.

- `f(0)` is the derivative with every compartment at zero; this is the
  model-code part of `R`.
- `f(e_j) - f(0)`, where `e_j` has a one in compartment `j` and zeros
  elsewhere, is column `j` of `A`.

That is `n + 1` calls to the model per advance. The compartment On/Off
flags are applied to the result, but the infusion rates are not; they
are added back separately so that the probe only changes when the model
coefficients change. Because the probe goes through the model code,
anything you write in `$LINCMT` (extra compartments such as AUC,
`SS_ADVANCE`, equations that depend on covariates or parameters) is part
of `A` without any special handling.

### Detecting changes in the matrix

The matrix is probed at every advance and compared, value for value, to
the one already in use. Parameters, covariates, an `idata` value, a
change in the On/Off flags or the start of steady state can all change
the matrix between records, and comparing the probe directly means none
of these needs a notification or a reset. For the same reason nothing is
reset at a new ID: two IDs with identical coefficients share the same
decomposition.

When the probe differs from the stored matrix, mrgsolve checks that the
model is linear before accepting it. It evaluates the model at one more
point `v` and compares `f(v)` with `A v + R`. A different `v` is used
for each check (cycling through 16 fixed vectors with no simple relation
to each other, so a coefficient can’t hide at a round-number point). The
agreement is required to be within `1e-9` relative to the size of the
terms in each row. A mismatch stops the simulation with the error “the
model is not linear in the compartments”. This is why the check is only
a sample: a nonlinear model that happens to look linear at the probe
points passes, and time dependence goes unnoticed because the model is
always evaluated at the start of the interval.

### Advancing the state

There are two ways to advance the state, chosen per matrix.

**Eigendecomposition.** A matrix that is used for several advances is
decomposed once, `A = V L V^-1`, with Armadillo’s `eig_gen`. Write
`c = V^-1 y` and `d = V^-1 R`. The solution is

`y(t + h) = V ( exp(L h) c + h phi1(L h) d )`

where `phi1(z) = (exp(z) - 1) / z` and `phi1(0) = 1`, so a zero
eigenvalue (a compartment with nothing leaving it, like AUC) is not a
special case. `L` is diagonal, so an advance is a few small
matrix-vector products. If every eigenvalue and eigenvector is real, the
arithmetic is done in real numbers; otherwise it is done in complex
numbers and the real part is kept. `V^-1 R` is stored and recalculated
only when an infusion starts or stops.

A decomposition is only used when it is trustworthy. The error in the
solution is about `1e-16 / rcond(V)`, so mrgsolve computes the
reciprocal condition number of `V` and rejects the decomposition if it
is below `1e-3`. Defective and nearly defective matrices fail this test
(for example, `KA` equal to the elimination rate constant, or a chain of
transit compartments with identical rates), as does any matrix where
`eig_gen` or the inverse fails. Those matrices use the second method.

**Matrix exponential.** The exponential of `[A R; 0 0] * h` is
calculated directly. For `n + 1 <= 9` this uses a small routine in the
package: scale the matrix so its 1-norm is at most 1/4, sum a degree 12
Taylor series with the Paterson-Stockmeyer scheme (six matrix products),
and square the result back up. The truncation error is about `1e-18`
after scaling. Larger systems use Armadillo’s `expmat`. The last
exponential is kept, along with the augmented matrix and `h` it was
calculated for, and is reused when both are the same, for example on a
regular sampling grid.

**When to decompose.** Decomposing costs more than a single exponential,
so it only pays off when the matrix is used again. The solver waits
until a matrix has been used for 5 advances (a break-even point from
timing measurements) before decomposing it. It also tracks the average
number of advances that recent matrices lasted. If they have been
lasting well beyond 5 advances it decomposes at the second advance; if
they have been replaced quickly (sparse sampling, or covariates that
change at nearly every record), it waits much longer, so the
decomposition isn’t wasted on matrices that are about to change.

### Accuracy and speed

Both methods give the solution at the next time directly, with errors
around `1e-13` for well-conditioned problems, and there is no step size
to control. Stiffness isn’t an issue for either method. In our
benchmarks `expm` ran at roughly 0.1 to 0.3 microseconds per record when
the matrix changes rarely, compared with about 1 for `lsoda`. It isn’t
always faster: with many compartments (8 or more) and a matrix that
changes every few records, the per-record probe and exponential cost
about as much as, or a little more than, `lsoda`. Those numbers come
from one machine and are only a guide. The main reasons to choose `expm`
are accuracy, freedom from tolerance and stiffness concerns, and being
able to add compartments in `$LINCMT` (which the closed-form `$PKMODEL`
solutions can’t do).
