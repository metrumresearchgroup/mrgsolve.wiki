# Issues with using `mrgsolve` on Windows platforms
Please share your experience with `mrgsolve` on Windows platform.  `mrgsolve` will work on Windows, but we are not every day Windows users.  If you are a Windows user, any feedback you can provide (on the [Google Group](https://groups.google.com/a/metrumrg.com/forum/#!forum/mrgsolve)) would be greatly appreciated.

# Error messages you might encounter

When `R` cannot find one of the tools to build the shared object, the 
error message might look like this:

```
> mod <- mcode("test",code=code)
Compiling test.cpp.cpp ... Warning messages:
1: running command 'make -f "C:/PROGRA~1/R/R-32~1.5/etc/x64/Makeconf" -f "C:/PROGRA~1/R/R-32~1.5/share/make/winshlib.mk" SHLIB_LDFLAGS='$(SHLIB_CXXLDFLAGS)' SHLIB_LD='$(SHLIB_CXXLD)' SHLIB="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll" WIN=64 TCLBIN=64 OBJECTS="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.o" shlib-clean' had status 127 
2: running command 'make -f "C:/PROGRA~1/R/R-32~1.5/etc/x64/Makeconf" -f "C:/PROGRA~1/R/R-32~1.5/share/make/winshlib.mk" SHLIB_LDFLAGS='$(SHLIB_CXXLDFLAGS)' SHLIB_LD='$(SHLIB_CXXLD)' SHLIB="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll" WIN=64 TCLBIN=64 OBJECTS="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.o"' had status 127 
Warning: Compile did not succeed.  Returning NULL.
Warning message:
running command 'R CMD SHLIB  --preclean C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.cpp -o C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll' had status 1 
```

Note that we get warnings from make but not even any messages from the compiler.  Look for `status 127`.


# Set a path for your `R` session
You might try this to get Rtools directories into your path if you lack administrative access to your computer.  Another (better?) alternative is to use the `installr` package (https://cran.r-project.org/web/packages/installr/) [as suggested on the discussion group](https://groups.google.com/a/metrumrg.com/d/msg/mrgsolve/8VOn61MiI1M/hXDCWcIGEQAJ).


````r

.libPaths("c:/Rlibs")

Sys.setenv(R_LIBS="c:/Rlibs")

path <- "C:\\Program Files\\R\\R-3.2.3\\bin\\x64;c:\\Rtools32\\bin;c:\\Rtools32\\gcc-4.6.3\\bin;"

path <- paste(path, Sys.getenv("PATH"), sep=";")

Sys.setenv(PATH=path)

Sys.getenv("PATH")
````

## Manually set your path in R
Follow these instructions for setting your system search path in `R`.  It is better if you can set `PATH` in a system-wide environment variable.  Only use the method detailed here if you are unable to make system-wide changes to `PATH`.

Look for your home directory:
```r
Sys.getenv("HOME")

[1] "C:\\Users\\kyleb\\Documents"
```

Also, check the value of `PATH` __before making any changes__ to the `.Renviron` file.

```r
Sys.getenv("PATH")
```

Open a file in your `HOME` directory called `.Renviron`.  In the `.Renviron` file, put the complete system search path, including the locations of your `Rtools` tool chain.

__For example__:
```r
PATH="C:\\Program Files\\R\\R-3.2.3\\bin\\x64;c:\\Rtools32\\bin;c:\\Rtools32\\gcc-4.6.3\\bin;"
```

This will overwrite the `PATH` environment variable that you checked in the previous step.  Make sure you include __all__ directories that you want in your path in this path statement. 

When `R` starts up, it will read `.Renviron` and set the `PATH` environment variable (and any other environment variable you want to set here).

__For more information__:

See [?Startup](http://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html)
Also, see: [?readRenviron](http://stat.ethz.ch/R-manual/R-devel/library/base/html/readRenviron.html)
