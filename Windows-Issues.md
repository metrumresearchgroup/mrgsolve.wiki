# Issues with using `mrgsolve` on Windows platforms
Please share your experience with `mrgsolve` on Windows platform.  `mrgsolve` will work on Windows, but we are not every day Windows users.  If you are a Windows user, any feedback you can provide (on the [Google Group](https://groups.google.com/a/metrumrg.com/forum/#!forum/mrgsolve)) would be greatly appreciated.


## Spaces in project directory path
  * __Issue__: compiling a model will not work if there are spaces in the path to the model specification file
  * __Resources__: [mrgsolve code to use alternate project directory](https://gist.github.com/kylebmetrum/97a4d81841db9b45bc7f)

__DETAILS__
You can check for spaces by running your project directory through `normalizePath`.  So, if the project directory is the current working directory, try
`normalizePath(getwd())` to see if there are spaces in the normalized path.  If so, there will likely be an error when trying to compile a model.  This will appear like there is some issue with the compiler, but it is only that the space in the path is causing problems.

The upcoming release will cause a error to be generated if spaces are found in the normalized path and I will continue to try to find a way to manage the paths a way that would allow spaces and work across platforms. This might seem to be easy to do at first glance, but the path needs to satisfy several different requirements, including the paths used in `getLoadedDLLs()`.

Until then, you can try code like the example given [here](https://gist.github.com/kylebmetrum/97a4d81841db9b45bc7f) to create a working directory that will keep `mrgsolve` happy. 


You might see a compilation error message like this:

    Compiling ... C:/PROGRA~1/R/R-32~1.3/etc/i386/Makeconf:204: warning: overriding commands for target `.m.o'
    C:/PROGRA~1/R/R-32~1.3/etc/i386/Makeconf:197: warning: ignoring old commands for target `.m.o'
    make: *** No rule to make target `Baron/Documents/mrgsolve/pkpdExample.dll''.  Stop.
    Warning message:
    running command 'make -f "C:/PROGRA~1/R/R-32~1.3/etc/i386/Makeconf" -f "C:/PROGRA~1/R/R-32~1.3/share/make/winshlib.mk"            
    SHLIB_LDFLAGS='$(SHLIB_CXXLDFLAGS)' SHLIB_LD='$(SHLIB_CXXLD)' SHLIB="C:/Users/Kyle" PKG_LIBS='C:/Users/Kyle          
    Baron/Documents/mrgsolve/pkpdExample.dll' OBJECTS="Baron/Documents/mrgsolve/pkpdExample.cpp.o"' had status 2 
    Warning: Compile did not succeed.  Returning NULL.
    Warning message:
    running command 'R CMD SHLIB C:/Users/Kyle Baron/Documents/mrgsolve/pkpdExample.cpp.cpp -o C:/Users/Kyle     
    Baron/Documents/mrgsolve/pkpdExample.dll' had status 1 



# Set a path for your `R` session
You might try this to get Rtools directories into your path if you lack administrative access to your computer.  Another (better?) alternative is to use the `installr` package (https://cran.r-project.org/web/packages/installr/) [as suggested on the discussion group](https://groups.google.com/a/metrumrg.com/d/msg/mrgsolve/8VOn61MiI1M/hXDCWcIGEQAJ).

Get your path

    PATH <- Sys.getenv("PATH")

This is not in my path

    system("which dup")

Modify your path; put the new directory first.  __NOTE__ this update is illustrated on MAC OSX.  Update your path in a way that is specific for your system (for example: `"C:\\Program Files\\R\\R-3.2.3\\bin\\x64;c:\\Rtools\\bin;c:\\Rtools\\gcc-4.6.3\\bin` on Windows)

    Sys.setenv(PATH = paste0(normalizePath("~/script"), ":", PATH))

    Sys.getenv("PATH")

    "/Users/kyleb/script:/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin:/usr/local/MacGPG2/bin

Test again

    system("which dup")
    ## [0]

If you have a home directory defined you can set the environment in a
file called `.Renviron`

See [?Startup](http://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html)

    ## Example .Renviron on Windows
    R_LIBS="C:/R/library"
    MY_TCLTK="c:/Program Files/Tcl/bin"

Just set `PATH` in `.Renviron`; those directories will get put at the
beginning of your path.

 Also, see: [?readRenviron](http://stat.ethz.ch/R-manual/R-devel/library/base/html/readRenviron.html)
