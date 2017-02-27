Installing packages in `R`
--------------------------

If you are not familiar with installing packages in `R`, please see <https://cran.r-project.org/web/packages/> or `R> help("INSTALL")` or `R> help("install.packages")` for help.

Required packages for installing `mrgsolve`
-----------------

The following required packages must be installed before installing `mrgsolve`:

1.  `BH`
2.  `Rcpp`
3.  `RcppArmadillo`
4.  `dplyr`

All of these required packages are available on `CRAN`. `mrgsolve` imports from `dplyr` and links to `BH`, `Rcpp`, and `RcppArmadillo`. For the purposes of this document, they will be referred to as dependencies insofar as they are required to install and run `mrgsolve`. But note well that they are not technically dependencies the way `R` uses that term. Only the package namespaces and not the packages themselves will be loaded when `mrgsolve` is loaded.

There are minimum version numbers for each dependency. R will issue an error during `mrgsolve` installation if insufficient versions of dependencies are currently installed. See the `DESCRIPTION` file in the `.tar.gz` archive for minimum dependency version numbers. Also, note that each required package with respect to `mrgsolve` may have requirements of their own. Install all required packages and their requirements as well prior to installing `mrgsolve`.

**NOTE**: `Rcpp` and `RcppArmadillo` **must be installed from source** packages (e.g. `install.packages("Rcpp", type="source")`). Also, whenever new versions of `Rcpp`, `RcppArmadillo` or `mrgsolve` are installed, it is good practice to re-install / re-compile all three of these packages (see `Compilers` below).

Suggested packages
------------------

These packages may be needed to perform certain tasks in `mrgsolve`:

1.  `lattice`
2.  `testthat`
3.  `XML`

`R` users usually already have `lattice` installed on their system. `testthat` and `XML` are only required for a few tasks and the majority of the simulation work can be done without them.
