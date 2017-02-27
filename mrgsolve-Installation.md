-   [Prerequisites](#prerequisites)
-   [Compilers](#compilers)
-   [Obtaining `mrgsolve`](#obtaining-mrgsolve)
-   [Dependencies](#dependencies)
-   [Test the installation](#test-the-installation)
-   [Upgrading to a new version](#upgrading-to-a-new-version)

Prerequisites
=============

-   `R`: <https://cran.r-project.org/>
    -   Currently R &gt;= `3.1.2` is required
    - __IMPORTANT__ Install `R` in a location such that no spaces are in the path to `R` executable; this is usually not an issue on `unix` type machines (`linux` or `MacOSX`) but can cause problems on `windows`.  This means, do not install `R` in `c:\Program Files`; you won't be able to install packages from source or compile your model.  For reference see [this answer on SO](http://stackoverflow.com/questions/25896508/error-when-installing-r-package-using-rstudio/25897083#25897083).
-   Seriously consider running in [Rstudio](https://www.rstudio.com/) if possible. This is not required but is recommended.
-   Compilers: `C++` and `gfortran` (see the `Compilers` section below)

Compilers
====================
There is a [separate wiki page](compilers-and-mrgsolve) for information on compilers required to use `mrgsolve`.  Please visit that page and make sure the compiler is properly installed before proceeding to the next steps.


Installing the `mrgsolve` `R` package
====================

It is recommended to install `mrgsolve` with the `devtools` package. 

```r
install.packages("devtools")
```

Use the `install_github` function.
```r
devtools::install_github("metrumresearchgroup/mrgsolve", type="source")
```

See the [releases page](https://github.com/metrumresearchgroup/mrgsolve/releases) to download a specific release.  Be sure to download the tarball (e.g. `mrgsolve_x.y.z.tar.gz`).  To install from the tarball use:

```r
install.packages("mrgsolve_x.y.z.tar.gz", repos=NULL)
```

If you are interested in testing a certian feature that is only available on the `dev` branch, use

```r
devtools::install_github("metrumresearchgroup/mrgsolve", ref="dev")
```

Dependencies
============

Installing `mrgsolve` via `devtools::install_github` will also install required dependencies. It is best practice to use the most recent version of `mrgsolve` and recent versions of all depencencies. 

An important note: always install `Rcpp` and `RcppArmadillo` from source
```r
install.packages(c("Rcpp", "RcppArmadillo"), type="source")
````

For more / specific information on dependencies, see [this page](mrgsolve-dependencies).


Test the installation
==========================

``` r
library(mrgsolve)
?mrgsolve
example("mrgsolve")
```

Upgrading to a new version
==========================

Users are encouraged to re-install or re-compile `Rcpp` and `RcppArmadillo` prior to upgrading to a new version of `mrgsolve`. To upgrade `mrgsolve`, simply install again from GitHub.

<hr>
<center>
© 2017 Metrum Research Group, LLC<br><a href="http://www.metrumrg.com">www.metrumrg.com</a>
</center>
