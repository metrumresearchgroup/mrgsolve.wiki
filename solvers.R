#' ---
#' title: Choosing a solver in mrgsolve
#' output: github_document
#' date: ""
#' author: ""
#' ---

#+ include=FALSE, message=FALSE
knitr::opts_chunk$set(comment='.', fig.path="img/solvers-", message=FALSE)

#+ message=FALSE
library(mrgsolve)
library(dplyr)

#'
#' # Choosing a solver in mrgsolve
#'
#' A model's structure should not force you onto the slowest way of solving it.
#' mrgsolve has several ways to advance a model through time and you can
#' change between them with a small edit to the model or a single argument
#' to `mrgsim()`.
#'
#' | Method | How you ask for it | Good for |
#' |---|---|---|
#' | `lsoda` (default) | nothing | general ODE models, including stiff ones |
#' | `tsit`, `vern` | `solver = ` | non-stiff ODE models |
#' | Closed form | `$PKMODEL` | 1-, 2-, 3-compartment PK, with optional `auc = TRUE` |
#' | Matrix exponential (`expm`) | `$PLUGIN lincmt` | any linear compartment model |
#'
#' This page walks through the syntax for each. There are no timings or
#' accuracy comparisons here; the point is to show what is available and how
#' to switch.
#'

#'
#' # ODE solvers: `lsoda`, `tsit` and `vern`
#'
#' Models written with `$ODE` use `lsoda` unless you say otherwise.
#' `tsit` (Tsitouras 5(4)) and `vern` (Verner 7(6)) are explicit
#' Runge-Kutta solvers that work well for non-stiff problems.
#'
#' Start with a model from the model library
#'
mod <- modlib("pk2cmt", quiet = TRUE)

#'
#' `solver()` with one argument reports the current solver
#'
solver(mod)

#'
#' With a second argument it returns an updated model
#'
mod_tsit <- solver(mod, "tsit")

solver(mod_tsit)

#'
#' `update()` does the same thing
#'
mod_vern <- update(mod, solver = "vern")

solver(mod_vern)

#'
#' The solver is shown when you print the model (see the last line of
#' the output below)
#'
mod_tsit

#'
#' You can also pick the solver for a single run, without changing the model
#'
dose <- ev(amt = 100, ii = 12, addl = 3)

out <- mrgsim(mod, dose, end = 48, delta = 12, solver = "vern")

out

#'
#' The solver can also be set in the model file with `$SET`
#'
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

#'
#' `rtol` and `atol` still apply to the ODE solvers
#'
out <- mrgsim(mod, dose, end = 48, delta = 12, rtol = 1e-8, atol = 1e-10)

out

#'
#' # Closed-form models with `$PKMODEL`
#'
#' For one-, two- and three-compartment PK models, `$PKMODEL` uses an
#' analytical solution and no ODE solver at all. Here is a two-compartment
#' model with first-order absorption
#'
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4
$TABLE double CP = A2/V2;
$CAPTURE CP
'

mod <- mcode("pk2", code)

mrgsim(mod, dose, end = 48, delta = 12)

#'
#' The compartments are named `A1`, `A2`, `A3` automatically.
#'
#' ## Adding AUC: `auc = TRUE`
#'
#' Cumulative AUC of the central concentration (central amount divided by the
#' central volume) is one argument away. An extra compartment named
#' `AUC` is added after the PK compartments
#'
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4, auc = TRUE
$TABLE double CP = A2/V2;
$CAPTURE CP
'

mod <- mcode("pk2-auc", code)

names(init(mod))

mrgsim(mod, dose, end = 48, delta = 12)

#'
#' Nothing else changes: the model is still solved in closed form, the other
#' compartments are exactly what they were without AUC, and a model that does
#' not ask for AUC does not pay for it.
#'
#' Before this was available, getting AUC meant rewriting the model with
#' `$ODE` and an extra `dxdt_AUC` equation. That still works, and is
#' what you'd do for a model that is not linear, but you don't need it
#' for a standard PK model.
#'
#' ## Other ways to write the same thing
#'
#' `ncmt` and `depot` instead of `advan`
#'
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL ncmt = 2, depot = TRUE, auc = TRUE
'

mod <- mcode("pk2-auc-ncmt", code)

names(init(mod))

#'
#' Your own compartment names; list only the PK compartments with `cmt`
#' and `AUC` is appended
#'
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL ncmt = 2, depot = TRUE, cmt = "GUT CENT PERIPH", auc = TRUE
'

mod <- mcode("pk2-auc-cmt", code)

names(init(mod))

#'
#' If you declare compartments with `$CMT`, the last one is the AUC
#' compartment (and it can have any name)
#'
code <- '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$CMT GUT CENT PERIPH AUCC
$PKMODEL advan = 4, auc = TRUE
'

mod <- mcode("pk2-auc-cmt2", code)

names(init(mod))

#'
#' One- and three-compartment models work the same way
#'
code <- '
$PARAM CL = 1, V2 = 20, Q3 = 2, V3 = 10, Q4 = 0.5, V4 = 50, KA = 1
$PKMODEL advan = 12, auc = TRUE
'

mod3 <- mcode("pk3-auc", code)

names(init(mod3))

mrgsim(mod3, dose, end = 48, delta = 12)

#'
#' ## AUC with infusions and at steady state
#'
#' Infusions and doses at any record are handled
#'
mod <- mcode("pk2-auc-inf", '
$PARAM CL = 1, V2 = 20, Q = 2, V3 = 10, KA = 1
$PKMODEL advan = 4, auc = TRUE
')

inf <- ev(amt = 100, cmt = 2, rate = 50) + ev(amt = 100, cmt = 2, time = 24)

mrgsim(mod, inf, end = 48, delta = 8)

#'
#' When a dose is given at steady state (`ss = 1`), the `AUC` compartment
#' is not accumulated while the system is advanced to steady state. It starts
#' at zero, so the AUC after one dosing interval is the interval AUC, which at
#' steady state is `dose / CL`
#'
ss <- ev(amt = 100, ii = 12, ss = 1)

mrgsim(mod, ss, end = 24, delta = 12)

#'
#' # Linear compartment models: `lincmt`
#'
#' `$PKMODEL` covers the standard one-, two- and three-compartment models. For
#' other linear compartment models, write down the rate constants as you would
#' in NONMEM and let mrgsolve write the equations.
#' `K12` is the rate constant from compartment 1 to compartment 2 (by position
#' in the compartment list), and `K10` is elimination from compartment 1.
#'
#' ## `$PLUGIN lincmt`
#'
#' The `lincmt` plugin turns the rate constants into a linear system and solves
#' it with a matrix exponential (`solver = "expm"`, like NONMEM's ADVAN5).
#' Here is the same two-compartment model with a depot, plus an `AUC`
#' compartment
#'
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

mrgsim(mod, dose, end = 48, delta = 12)

#'
#' This model is in the model library as `pk2lin`
#'
mod <- modlib("pk2lin", quiet = TRUE)

solver(mod)

#'
#' ## Switching a linear model between solvers
#'
#' The same model can be solved with `expm` or with any of the ODE solvers.
#' You write the model once and choose the solver afterwards
#'
mod_lsoda <- solver(mod, "lsoda")

solver(mod_lsoda)

mod_tsit <- solver(mod, "tsit")

solver(mod_tsit)

mod_back <- solver(mod_lsoda, "expm")

solver(mod_back)

#'
#' As with the ODE solvers you can do this for a single run
#'
mrgsim(mod, dose, end = 48, delta = 12, solver = "lsoda")

#'
#' ## Using an ODE solver with `lincmt`
#'
#' The plugin writes `dxdt_` equations from the rate constants, so the same
#' model can use any of the ODE solvers. Choose the solver in `$SET` or when
#' you read the model
#'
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

solver(mod, "expm") %>% solver()

#'
#' Any `$ODE` code that you add follows the generated equations, so you can
#' add to them with `+=` or replace one with `=`. If that code makes the model
#' nonlinear (for example, saturable elimination added with `+=`), use an ODE
#' solver.
#'
#' ## Extra compartments in `$ODE`
#'
#' Compartments that no rate constant touches can be linear functions of the
#' PK compartments and they still work with the matrix exponential. Here is an
#' effect compartment driven by the central concentration
#'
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

#'
#' # Limits of the matrix exponential
#'
#' `expm` is only for linear systems, and it is only offered for models that
#' use `$PLUGIN lincmt`. Asking for it elsewhere is an error
#'
mod <- modlib("pk2cmt", quiet = TRUE)

try(solver(mod, "expm"))

#'
#' For a nonlinear model, write it with `$ODE` and use `lsoda`, `tsit` or `vern`.
#' For example, Michaelis-Menten elimination
#'
code <- '
$PARAM VMAX = 10, KM = 2, V = 20
$CMT CENT
$ODE
dxdt_CENT = -VMAX * (CENT/V) / (KM + CENT/V);
'

mod <- mcode("mm", code)

mrgsim(mod, ev(amt = 100), end = 24, delta = 6, solver = "tsit")

#'
#' # Which should I use?
#'
#' * Standard one-, two- or three-compartment PK, including AUC:
#'   `$PKMODEL` (add `auc = TRUE` if you want the AUC).
#' * A linear compartment model that isn't one of those (more compartments,
#'   a different structure, an effect compartment): `$PLUGIN lincmt`.
#' * Nonlinear or anything else: `$ODE`; the default `lsoda` is a good
#'   choice, and for non-stiff problems try `solver = "tsit"` or `"vern"`.
#' * Not sure, or want to compare: write the linear model with `lincmt` and
#'   switch with `solver()`, or pass `solver =` to `mrgsim()`.
#'
