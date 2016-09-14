##' ---
##' output: 
##'   md_document:
##'     variant: markdown_github
##' ---
#+ message=FALSE
library(mrgsolve)
#+ message=TRUE
library(doParallel)
#+ message=FALSE
library(ggplot2)
library(dplyr)
library(magrittr)
#+ echo=FALSE, message=FALSE

library(knitr)


opts_chunk$set(comment='.', fig.path="img/doParallel-")


##' 
##' # Parallel computation with `mrgsolve` and `doParallel`
##' 


##' I've been optimizing parameters for a large QSP model with a big data set (> 1000 patients) with lots of doses and other 
##' discontinuities (like hemodialysis sessions every 3 days for 6 months).  Simulating a single data set takes a 
##' couple of minutes if we don't parallelize.  That's not super convenient when optimizing parameters and we have a 
##' lot of repeated simulation to do.  
##' When I run on our [Metworx](http://www.metworx.com) system with 32 core master node, I can
##' split the data set by `ID` and push each `ID` to a different worker. It speeds things up a lot and I can estimate 6
##' parameters in 10 or 15 minutes using `newuoa` from [minqa](https://cran.r-project.org/web/packages/minqa/). 
##' 
##' Usually, I have been using `mclapply` from the `parallel` package because it is so conveinent and it comes with `R`.  
##' `mclapply` will only work on Mac or UNIX like systems, not Windows systems.  I also wondered about extra overhead
##' asssociated with forking processes to do the simulation every time the optimizer had a new set of parameters to evaluate.
##' 
##' This example shows how to do some simple parallelization with the `doParallel` package (https://cran.r-project.org/web/packages/doParallel/ and 
##' [see here](http://blog.revolutionanalytics.com/2015/10/updates-to-the-foreach-package-and-its-friends.html)).  `doParallel` will 
##' allow you to parallelize on Windows systems and it has a different setup that I'll demo here.  After loading a demo model
##' and data set, we will make and register a cluster.  We will set up the workers and export some variables.  Then run 
##' a simulation in parallel.  Finally, we will stop the cluster and look at the results.
##' 
##'   



##' 
##' # A demo model and data set
##' 

code <- '
  $PARAM CL=1.2, VC=50, KA=1.3
  $CMT DEPOT CENT
  $ADVAN2
  $MAIN 
    pred_CL = CL;
    pred_VC = VC;  
    pred_KA = KA;
  $TABLE double CP = CENT/VC;
  $CAPTURE CP
'
#+ message=FALSE
mod <- mread("doParallel", tempdir(),code)


##' Data set
data(exTheoph)
#+
head(exTheoph)



##' # Create, register, and set up a cluster
##' 
cl <- makeCluster(4)
#+
registerDoParallel(cl)

##' My production setup is a little more complicated and I needed 
##' to export some variables and functions. You might need to do this too but 
##' I don't believe it is absolutely required for this example.
##' 
##' 
tend <- 240
tdelta <- 0.1
sofile <- sodll(mod)
#'

##' 
clusterExport(cl, s(tend,tdelta,sofile))
##' Set up workers
##' You might have to explicitly load the model shared object
clusterCall(cl, function() {
  .libPaths("~/Rlibs/lib")
  library(mrgsolve)
  library(dplyr)
  library(magrittr)
  dyn.load(sofile)
})

##' 
##' # Run the model in parallel
##' 
##' We send  each `ID` going to a worker in this example.  There may be other 
##' strategies for splitting the work that will make more sense in your problem.
##' 

out <- foreach(r=exTheoph %>% split(.$ID)) %dopar% {
  mod %>%
    data_set(r) %>%
    mrgsim %>%
    as.tbl
} %>% bind_rows()


##' # Close  and summarize
stopCluster(cl)


##' 
head(out)

##'
ggplot(out, aes(time,CP,group=ID)) + 
  geom_line() + facet_wrap(~ID)


##' 
sessionInfo()




