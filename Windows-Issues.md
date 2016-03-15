# Issues with using `mrgsolve` on Windows platforms
Please share your experience with `mrgsolve` on Windows platform.  `mrgsolve` will work on Windows, but we are not every day Windows users.  If you are a Windows user, any feedback you can provide (on the [Google Group](https://groups.google.com/a/metrumrg.com/forum/#!forum/mrgsolve)) would be greatly appreciated.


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
