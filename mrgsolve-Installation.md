Installation guide
================

  - [Prerequisites](#prerequisites)
  - [Compilers](#compilers)
      - [Windows users](#windows-users)
          - [Tips for installing the `Rtools`
            toolchain](#tips-for-installing-the-rtools-toolchain)
          - [See also](#see-also)
      - [Mac OSX users](#mac-osx-users)
      - [Unix users](#unix-users)
      - [Test the installation](#test-the-installation)

# Prerequisites

  - `R`: <https://cran.r-project.org/>
      - Currently R \>= `3.1.2` is required
  - Seriously consider running in [Rstudio](https://www.rstudio.com/) if
    possible. This is not required but is recommended.
  - Compilers: `C++` and `gfortran` (see the `Compilers` section below)

# Compilers

Current versions of `C++` and `FORTRAN` compilers are required to use
`mrgsolve`. Available compilers and requirements may vary by operating
system. Please see system-specific instructions below. But note well
that **the toolchain that needs to be in place is the usual toolchain
required for ordinary use of `R`** (either to compile `R` from source or
to compile `R` packages from source). There is very detailed and
complete information on compilers to use with `R` on the `r-project`
website (<https://cran.r-project.org/doc/manuals/R-admin.html> and see
links below). There are no special compiler requirements to get
`mrgsolve` up and running; just install the compilers you would normally
need to use with `R` and `mrgsolve` will compile and you will be able to
compile your `mrgsolve` models.

## Windows users

You need to download and properly install the Windows toolset
(`Rtools`). Do not use any compiler other than the one provided by the
`r-project`. You **MUST** use `Rtools`. Please update to a recent
version even if you think you already have it installed.

### Tips for installing the `Rtools` toolchain

These tips are based on many hours spent helping people install `Rtools`
for Windows properly.

  - Read about [the Windows
    toolset](https://cran.r-project.org/doc/manuals/R-admin.html#The-Windows-toolset)
      - Especially if things are not working for you, there is important
        information to be found in this link. If you haven’t read this,
        read it now.  
  - Download `RtoolsXX.exe`
      - `XX` is the version number (e.g. `Rtools32.exe`)
      - Get the version number that corresponds to your version of `R`
      - Do not get a version that is not frozen yet; experience has told
        us that the latest / newest version isn’t at all the best
  - Install `RtoolsXX.exe`
      - When you are installing, pay attention for a prompt asking about
        changing the `PATH`; make sure that the installer updates `PATH`
  - Check your `PATH` environment variable in `R`
      - Use the command `Sys.getenv("PATH")` **in R, after restarting**
        to make sure the proper directories are listed there. `R` will
        not find the toolchain unless the `PATH` is correctly
      - If `PATH` is not properly set, try to set it with a system-wide
        environment variable
      - If a system-wide environment variable is not posible, there are
        some other options
        [here](https://github.com/metrumresearchgroup/mrgsolve/wiki/Windows-issues)
  - Install `Rcpp`, `RcppArmadillo`, and `mrgsolve` all from source
      - Do this even if you think you already have them installed; it is
        important to re-install these packages **after** installing
        `Rtools`
      - To install from source: `install.packages(c("Rcpp",
        "RcppArmadillo"), type="source")`
  - Common error messages from incorrect Windows installs can be found
    [here](https://github.com/metrumresearchgroup/mrgsolve/wiki/Windows-issues#error-messages-you-might-encounter)

### See also

  - [Rtools install instructions on the rstan github
    page](https://github.com/stan-dev/rstan/wiki/Install-Rtools-for-Windows)

## Mac OSX users

Install C++ and gfortran compilers found here:
<https://cran.r-project.org/bin/macosx/tools/>

## Unix users

UNIX usually include `C++` and `FORTRAN` compliers. If not, install
`gcc`.

## Test the installation

``` r
library(mrgsolve)
?mrgsolve
example("mrgsolve")
```
