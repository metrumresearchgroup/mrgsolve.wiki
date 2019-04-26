# Issues with using `mrgsolve` on Windows platforms
Please share your experience with `mrgsolve` on Windows platform.  
`mrgsolve` will work on Windows, but we are not every day Windows users.  
If you are a Windows user, any feedback you can provide (on the 
[issue tracker](https://github.com/metrumresearchgroup/mrgsolve/issues)) would 
be greatly appreciated.

# Error messages you might encounter

When `R` cannot find one of the tools to build the shared object, the 
error message might look like this:

```
> mod <- mcode("test", code)
Compiling test.cpp.cpp ... Warning messages:
1: running command 'make -f "C:/PROGRA~1/R/R-32~1.5/etc/x64/Makeconf" -f "C:/PROGRA~1/R/R-32~1.5/share/make/winshlib.mk"
SHLIB_LDFLAGS='$(SHLIB_CXXLDFLAGS)' SHLIB_LD='$(SHLIB_CXXLD)' SHLIB="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll" WIN=64
TCLBIN=64 OBJECTS="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.o" shlib-clean' 
had status 127 
2: running command 'make -f "C:/PROGRA~1/R/R-32~1.5/etc/x64/Makeconf" -f "C:/PROGRA~1/R/R-32~1.5/share/make/winshlib.mk"
SHLIB_LDFLAGS='$(SHLIB_CXXLDFLAGS)' SHLIB_LD='$(SHLIB_CXXLD)' SHLIB="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll" WIN=64
TCLBIN=64 OBJECTS="C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.o"' 
had status 127 
Warning: Compile did not succeed.  Returning NULL.
Warning message:
running command 'R CMD SHLIB  --preclean C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test.cpp.cpp -o
C:/Users/kyle/AppData/Local/Temp/RtmpsLHco7/test23fc7d0c13bb.dll' had status 1 
```

Note that we get warnings from make but not even any messages from the compiler.  
Look for `status 127`.

# Persistent change to PATH for R
Follow these instructions for setting your system search path in `R`.  It is 
better if you can set `PATH` in a system-wide environment variable.  Only use 
the method detailed here if you are unable to make system-wide changes to 
`PATH`.

Edit the file in your `HOME` directory called `.Renviron`

```r
file.edit("~/.Renviron")
```

In the `$HOME/.Renviron` file, add the path to your Rtools installation.

__For example__
```r
PATH="c:/Rtools/bin;${PATH}"
```

Be sure to put quotes around the value and use a semi-colon (`;`) to 
separate the Rtools part from the other `PATH` items.

When `R` starts up, it will read `$HOME/.Renviron` and set the `PATH` environment 
variable (and any other environment variable you want to set here).

```r
Sys.getenv("PATH")
```

If you installed Rtools in a non-standard location, you will also need to 
set the `BINPREF` variable.  For example, if you had to install Rtools to 
`c:/myRtools/` then put the following in `$HOME/.Renviron`:


```r
PATH=c:/myRtools/bin;${PATH}

BINPREF="c:/myRtools/mingw_$(WIN)/bin/"
```

Note: the `BINPREF` value must end in a trailing frontslash.


# Set a path for your `R` session


````r
rtools <- "c:/Rtools/bin"

path <- paste0(unique(c(rtools, Sys.getenv("PATH"))), collapse=";")

Sys.setenv(PATH=path)
```

Then check to make sure the path is correct
```r
Sys.getenv("PATH")
````



__For more information__:

See [?Startup](http://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html)
Also, see: [?readRenviron](http://stat.ethz.ch/R-manual/R-devel/library/base/html/readRenviron.html)
