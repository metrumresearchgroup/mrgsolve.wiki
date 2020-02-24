#' ---
#' title: Parallel computation with mrgsolve and future
#' output: github_document
#' date: ""
#' author: ""
#' ---

#+ include=FALSE, message=FALSE
knitr::opts_chunk$set(comment='.', fig.path="img/future-", message=FALSE)
options(mrgsolve.soloc = "build")

#+ message=FALSE
library(mrgsolve)

#+ message=TRUE
library(future.apply)

#+ message=FALSE
library(tidyverse)
theme_set(theme_bw())

#' 
#' # Parallel computation with mrgsolve and future
#' 
library(future.apply)
library(tidyverse)
#+ include=FALSE
theme_set(theme_bw())
#+
#' 
#' The document illustrates how simulations with mrgsolve can be run in 
#' parallel.  This approach should replace previous advice regarding the 
#' doParallel pacakge. 
#' 
#' 
#' Please read to the bottom for important details.
#' 

#' 
#' # A demo model and data set
#' 

code <- '
  [ param ]  CL=1.2, V=50, KA=1.3
  [ pkmodel ]  cmt="DEPOT CENT", depot=TRUE
  [ table ]  capture CP = CENT/(V/1000);
'
#+ message=FALSE
mod <- mcode_cache("future_model",code)

#' Data set
data(exTheoph)

#+
head(exTheoph)

#' # Set the plan
#' 
#' The plan says how the jobs are to be executed.  In order to parallelize
#' with forking, we must enable it first
options(future.fork.enable=TRUE)

#' Now select the plan and the number of workers
plan(multiprocess, workers = 8)

#' The multiprocess plan will use multicore evaluation (with forked R processes)
#' if it is supported, otherwise it will use multisession (basically a cluster
#' like doParallel).




#' # Run the model in parallel
#' 
#' As one example, we send  each `ID` going to a worker in this example.  
#' There are probably other strategies for splitting the work that will make 
#' more sense in your problem.
#' 

sp <- split(exTheoph,exTheoph$ID)


#+
out <- future_lapply(sp, function(chunk) {
  mrgsim_df(mod,chunk) 
}) %>% bind_rows()


#+
head(out)

#+ doParallel-plot
ggplot(out, aes(time,CP,group=ID)) + 
  geom_line() + facet_wrap(~ID)


#' # Run a simulation in replicate
#' 
#' Say we want to run 5 replicate simulations of `exTheoph`.  The code 
#' would be
#' 
out <- future_lapply(seq(5), function(i) {
  mrgsim(mod,exTheoph) %>% mutate(rep = i)  
}) %>% bind_rows()

#+
head(out)
#+ 
dim(exTheoph)
#+
count(out,rep)


#' # Extra step required for multisession plan
#' 
#' If your system doesn't support forking, then multiprocess evaluation 
#' will switch to multisession.  multisession evaluation is done in another
#' R session.  Basically future sets up a cluster for you.  
#' 
#' **This requires one extra step in your code.**  Inside the code you run 
#' on the worker, you need to call `loadso()`.  This function finds the 
#' model shared object (the compiled code underlying your model) and loads
#' it into the new session.  
#' 

#+
plan(multisession, workers = 2)

#+
out <- future_lapply(seq(5), function(i) {
  loadso(mod)
  mrgsim(mod,exTheoph) %>% mutate(rep = i)
}) %>% bind_rows()

#' If you don't do this step you will see
plan(multisession, workers = 2)

try(
  out <- future_lapply(seq(5), function(i) {
    mrgsim(mod,exTheoph) %>% mutate(rep = i)  
  }) %>% bind_rows()
)

#+ 
devtools::session_info()




