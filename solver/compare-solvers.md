Solver comparison against LSODA
================

Each scenario uses the same events for three individuals. Body weight
scales clearance. For each output (`EV`, `CENT`, `PERIPH`, `AUC`, `CP`),
we divide the largest absolute difference by the largest absolute
reference value, with a denominator floor of `1e-8`. The table shows the
largest of these five ratios. Default LSODA serves as an unscored
baseline.

## Results

With mrgsolve 2.1.0.9000, **389 of 416 scored comparisons passed**
across 76 scenarios. The explicit solvers can stop with status `-11`
when stability limits the step size in the `big-` scenarios.

Reference: ode model, lsoda, rtol = 1e-12, atol = 1e-14

Individuals: 3 (WT = 50, 70, 100); output end = 96, delta = 1

The last row gives each tolerance. `*` marks a value above tolerance,
`E` indicates a simulation error and `-` marks a skipped run. We skip
tsit and vern for stiff systems and very large time steps.

| scenario | lsoda-default | tsit | vern | tsit-tight | vern-tight | expm | pkmodel |
|:---|---:|---:|---:|---:|---:|---:|---:|
| bolus-multi | 1.6e-08 | 4.2e-10 | 1.1e-10 | 6.1e-12 | 1.2e-12 | 9.6e-13 | 9.6e-13 |
| infusion-multi | 1.9e-08 | 6.6e-10 | 4.8e-11 | 2.3e-11 | 2.3e-12 | 2.1e-12 | 2.1e-12 |
| oral-multi | 9.1e-09 | 2.3e-10 | 4.4e-11 | 2.3e-12 | 7.5e-13 | 6.0e-13 | 6.0e-13 |
| oral-periph | 1.6e-08 | 3.0e-10 | 9.0e-11 | 4.1e-12 | 1.1e-12 | 9.6e-13 | 9.6e-13 |
| mixed-routes | 9.9e-09 | 2.8e-10 | 6.9e-11 | 3.6e-12 | 8.4e-13 | 7.5e-13 | 7.5e-13 |
| overlap-infusions | 1.1e-08 | 3.7e-10 | 3.5e-11 | 3.7e-12 | 2.1e-12 | 2.1e-12 | 2.1e-12 |
| ss1-bolus | 8.1e-09 | 4.1e-10 | 7.4e-11 | 5.1e-12 | 4.8e-13 | 6.5e-13 | 6.5e-13 |
| ss1-oral | 8.5e-09 | 2.7e-10 | 4.2e-11 | 2.8e-12 | 1.9e-12 | 1.9e-12 | 1.9e-12 |
| ss1-infusion | 9.8e-09 | 5.1e-10 | 4.1e-11 | 6.2e-12 | 1.4e-12 | 1.4e-12 | 1.4e-12 |
| ss1-infusion-long | 1.8e-08 | 1.7e-09 | 1.4e-10 | 5.4e-12 | 1.6e-12 | 1.2e-12 | 1.2e-12 |
| ss1-oral-addl | 9.9e-09 | 2.7e-10 | 5.1e-11 | 2.8e-12 | 1.3e-12 | 9.6e-13 | 9.6e-13 |
| ss2-oral | 1.6e-08 | 2.4e-10 | 7.9e-11 | 4.0e-12 | 2.5e-12 | 2.5e-12 | 2.5e-12 |
| ss1-zero-order | 8.2e-09 | 6.8e-09 | 1.4e-10 | 4.3e-12 | 1.1e-12 | 9.5e-13 | 9.5e-13 |
| ss1-zero-order-oral | 6.4e-09 | 2.7e-10 | 3.0e-09 | 2.2e-11 | 3.3e-12 | 3.3e-12 | 3.3e-12 |
| ss1-zero-order-ii | 8.2e-09 | 6.8e-09 | 1.4e-10 | 4.3e-12 | 1.1e-12 | 9.5e-13 | 9.5e-13 |
| ss1-zero-order-then-doses | 9.9e-09 | 6.8e-09 | 1.4e-10 | 4.3e-12 | 1.6e-12 | 1.2e-12 | 1.2e-12 |
| ss1-zero-order-after-doses | 1.5e-08 | 3.5e-10 | 6.9e-11 | 4.3e-12 | 1.7e-12 | 1.3e-12 | 1.3e-12 |
| ss1-zero-order-F | 8.2e-09 | 6.8e-09 | 1.4e-10 | 4.3e-12 | 1.1e-12 | 9.5e-13 | 9.5e-13 |
| ss1-zero-order-reset | 5.6e-09 | 6.8e-09 | 1.4e-10 | 4.3e-12 | 1.1e-12 | 9.5e-13 | 9.5e-13 |
| ss1-then-ss1 | 6.9e-09 | 3.7e-10 | 6.7e-11 | 4.6e-12 | 2.1e-12 | 2.1e-12 | 2.1e-12 |
| reset-evid3 | 9.6e-09 | 2.8e-10 | 4.7e-11 | 2.7e-12 | 8.5e-13 | 6.7e-13 | 6.7e-13 |
| reset-evid4 | 9.4e-09 | 2.6e-10 | 3.8e-11 | 2.9e-12 | 8.3e-13 | 7.2e-13 | 7.2e-13 |
| reset-then-ss | 9.9e-09 | 2.7e-10 | 5.1e-11 | 2.3e-12 | 1.1e-12 | 1.1e-12 | 1.0e-12 |
| reset-infusion | 1.4e-08 | 4.9e-10 | 3.2e-11 | 5.7e-12 | 1.7e-12 | 1.5e-12 | 1.5e-12 |
| auc-off-on | 9.9e-09 | 2.7e-10 | 4.9e-11 | 2.7e-12 | 9.6e-13 | 7.7e-13 | 7.7e-13 |
| auc-ss-bolus | 1.1e-08 | 4.1e-10 | 7.4e-11 | 5.8e-12 | 8.1e-13 | 7.9e-13 | 7.9e-13 |
| F-oral-multi | 9.1e-09 | 3.0e-10 | 5.0e-11 | 3.1e-12 | 1.3e-12 | 1.3e-12 | 1.3e-12 |
| F-bolus-multi | 1.5e-08 | 4.1e-10 | 1.7e-10 | 6.1e-12 | 1.2e-12 | 9.6e-13 | 9.6e-13 |
| F-infusion-multi | 1.4e-08 | 4.8e-10 | 7.7e-11 | 6.0e-12 | 1.9e-12 | 1.7e-12 | 1.7e-12 |
| F-ss-oral | 7.9e-09 | 2.3e-10 | 3.3e-10 | 3.9e-12 | 3.2e-12 | 3.2e-12 | 3.2e-12 |
| F-ss-infusion | 1.5e-08 | 7.0e-10 | 2.4e-11 | 5.5e-12 | 1.7e-12 | 1.7e-12 | 1.7e-12 |
| ALAG-oral-multi | 2.4e-08 | 4.6e-10 | 1.1e-10 | 6.2e-12 | 1.3e-12 | 9.9e-13 | 9.9e-13 |
| ALAG-bolus-multi | 1.7e-08 | 5.1e-10 | 1.1e-10 | 8.3e-12 | 1.1e-12 | 9.6e-13 | 9.6e-13 |
| ALAG-infusion-multi | 1.9e-08 | 5.6e-10 | 1.2e-10 | 5.6e-12 | 1.9e-12 | 1.5e-12 | 1.5e-12 |
| ALAG-ss-oral | 2.4e-08 | 4.3e-10 | 4.7e-10 | 3.8e-12 | 2.3e-12 | 2.3e-12 | 2.3e-12 |
| ALAG-ss-bolus | 1.5e-08 | 4.5e-10 | 6.0e-11 | 5.3e-12 | 2.3e-12 | 1.7e-12 | 1.7e-12 |
| ALAG-ss-infusion | 1.1e-08 | 3.9e-10 | 3.0e-11 | 5.8e-12 | 2.1e-12 | 1.9e-12 | 1.9e-12 |
| D-infusion-multi | 1.4e-08 | 2.3e-09 | 7.9e-11 | 2.0e-11 | 2.0e-12 | 1.8e-12 | 1.8e-12 |
| R-infusion-multi | 1.4e-08 | 1.1e-09 | 5.1e-11 | 2.1e-11 | 2.0e-12 | 1.8e-12 | 1.8e-12 |
| D-ss-infusion | 1.4e-08 | 7.5e-10 | 1.2e-10 | 4.7e-12 | 3.1e-12 | 3.1e-12 | 3.1e-12 |
| R-ss-infusion | 1.5e-08 | 7.5e-10 | 2.6e-11 | 5.4e-12 | 1.7e-12 | 1.7e-12 | 1.7e-12 |
| D-ss-infusion-long | 1.1e-08 | 2.5e-09 | 9.8e-11 | 6.6e-12 | 1.2e-12 | 1.2e-12 | 1.2e-12 |
| F-ALAG-D-multi | 2.6e-08 | 4.2e-10 | 1.4e-10 | 5.9e-12 | 2.0e-12 | 1.5e-12 | 1.5e-12 |
| F-ALAG-R-ss | 1.5e-08 | 4.9e-10 | 2.5e-11 | 5.8e-12 | 1.7e-12 | 1.7e-12 | 1.7e-12 |
| F-oral-ss2 | 1.6e-08 | 2.3e-10 | 8.2e-11 | 4.1e-12 | 2.4e-12 | 2.4e-12 | 2.4e-12 |
| F-ALAG-reset-evid3 | 2.6e-08 | 4.6e-10 | 1.3e-10 | 6.2e-12 | 1.7e-12 | 1.3e-12 | 1.3e-12 |
| F-ALAG-reset-evid4 | 2.3e-08 | 4.6e-10 | 1.2e-10 | 6.3e-12 | 1.8e-12 | 1.5e-12 | 1.5e-12 |
| simul-oral-bolus | 9.9e-09 | 2.8e-10 | 5.4e-11 | 2.8e-12 | 1.1e-12 | 1.1e-12 | 1.1e-12 |
| simul-three-cmt | 1.0e-08 | 2.2e-10 | 5.6e-11 | 3.4e-12 | 2.3e-12 | 2.3e-12 | 2.3e-12 |
| simul-bolus-infusion | 2.2e-08 | 4.7e-10 | 1.1e-10 | 6.8e-12 | 1.3e-12 | 1.3e-12 | 1.3e-12 |
| simul-ss1-then-bolus | 6.6e-09 | 2.6e-10 | 8.1e-11 | 3.1e-12 | 2.7e-12 | 2.7e-12 | 2.7e-12 |
| simul-bolus-then-ss1 | 8.5e-09 | 2.7e-10 | 4.2e-11 | 2.8e-12 | 2.4e-12 | 2.4e-12 | 2.4e-12 |
| simul-ss1-then-infusion | 1.8e-08 | 5.5e-10 | 1.5e-10 | 2.1e-11 | 1.8e-12 | 1.6e-12 | 1.6e-12 |
| simul-ss1-ss1 | 8.1e-09 | 4.1e-10 | 7.4e-11 | 5.1e-12 | 5.4e-13 | 7.6e-13 | 7.6e-13 |
| simul-ss1-ss2 | 7.3e-09 | 2.6e-10 | 1.2e-10 | 3.4e-12 | 1.9e-12 | 1.9e-12 | 1.9e-12 |
| simul-ss1-infusion-ss1-oral | 8.7e-09 | 2.7e-10 | 2.6e-10 | 2.7e-12 | 1.8e-12 | 1.8e-12 | 1.8e-12 |
| simul-late-ss1-bolus | 9.9e-09 | 2.5e-10 | 5.6e-11 | 2.8e-12 | 1.1e-12 | 7.7e-13 | 7.7e-13 |
| simul-F-ALAG-D | 2.6e-08 | 9.8e-10 | 1.5e-10 | 6.6e-12 | 2.4e-12 | 1.8e-12 | 1.8e-12 |
| simul-F-ALAG-ss | 2.4e-08 | 4.5e-10 | 1.2e-10 | 4.5e-12 | 2.7e-12 | 2.7e-12 | 2.7e-12 |
| stiff-oral-multi | 7.7e-09 | \- | \- | \- | \- | 2.4e-12 | 1.0e-11 |
| stiff-bolus-multi | 2.3e-09 | \- | \- | \- | \- | 2.0e-12 | 1.1e-11 |
| stiff-infusion-multi | 3.8e-09 | \- | \- | \- | \- | 2.1e-12 | 1.1e-11 |
| stiff-ss-oral | 4.7e-08 | \- | \- | \- | \- | 1.3e-11 | 2.3e-11 |
| stiff-ss-infusion | 5.5e-07 | \- | \- | \- | \- | 3.7e-11 | 4.8e-11 |
| stiff-mixed-routes | 1.4e-09 | \- | \- | \- | \- | 1.4e-12 | 1.0e-11 |
| big-steps-bolus | 1.6e-08 | E | E | E | E | 9.6e-13 | 9.6e-13 |
| big-steps-oral | 9.1e-09 | E | E | E | E | 6.0e-13 | 6.0e-13 |
| big-steps-slow | 9.9e-09 | E | E | E | E | 8.7e-12 | 8.7e-12 |
| big-steps-infusion-long | 1.8e-08 | E | E | 4.9e-11 | E | 8.6e-12 | 8.6e-12 |
| big-steps-ss | 8.5e-09 | E | E | E | E | 1.9e-12 | 1.9e-12 |
| big-gap-doses | 5.9e-09 | E | E | E | E | 2.1e-12 | 2.1e-12 |
| big-gap-slow | 6.7e-09 | E | E | E | E | 4.7e-12 | 3.7e-12 |
| huge-steps-bolus | 1.6e-08 | \- | \- | \- | \- | 9.6e-13 | 9.6e-13 |
| huge-steps-slow | 1.0e-08 | \- | \- | \- | \- | 1.4e-11 | 8.7e-12 |
| huge-steps-infusion-long | 3.2e-10 | \- | \- | \- | \- | 9.7e-14 | 9.5e-14 |
| huge-steps-stiff | 1.3e-09 | \- | \- | \- | \- | 8.2e-12 | 3.4e-12 |
| (tolerance) | baseline | 1e-07 | 1e-07 | 1e-10 | 1e-10 | 1e-10 | 1e-10 |

27 of 416 scored comparisons failed:

| scenario | config | err | tol | col |
|:---|:---|:---|:---|:---|
| big-steps-bolus | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-bolus | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-bolus | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-bolus | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-oral | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-oral | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-oral | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-oral | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-slow | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-slow | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-slow | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-slow | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-infusion-long | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-infusion-long | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-infusion-long | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-ss | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-ss | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-ss | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-steps-ss | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-doses | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-doses | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-doses | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-doses | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-slow | tsit | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-slow | vern | NA | 1e-07 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-slow | tsit-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
| big-gap-slow | vern-tight | NA | 1e-10 | error: error in evaluating the argument ‘x’ in selecting a method for function ‘as.data.frame’: simulation terminated. |
