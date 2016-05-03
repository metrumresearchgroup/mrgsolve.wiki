##' ---
##' title: "Time Grid Objects in mrgsolve"
##' author: "Kyle Baron"
##' output: 
##'   md_document:
##'     variant: markdown_github
##' ---
library(mrgsolve)
#+ echo=FALSE, message=FALSE
library(dplyr)
library(knitr)
opts_chunk$set(comment='.', fig.path="img/tgrid-")

##' 
##' # Time Grid Objects in mrgsolve
##' 

##' ## Simulation times in `mrgsolve`
mod <- mrgsolve:::house() %>% Req(CP) %>% ev(amt=1000,ii=24, addl=1000) 

##'
##' `mrgsolve` keeps track of a simulation `start` and `end` time and a 
##' fixed size step between `start` and `end` (called `delta`).  `mrgsolve`
##' also keeps an arbitrary vector of simulation times called `add`. 
##'

mod %>%
  mrgsim(end=4,delta=2,add=c(7,9,50)) %>%
  as.data.frame

##' # `tgrid` objects
##' 
##' The `tgrid` object abstracts this setup and allows us to make 
##' complicated sampling designs from elementary building blocks.
##' 
##' 

##' Make a day 1 sampling with intensive sampling around the peak and sparser otherwise
peak1 <- tgrid(1,4,0.1)
sparse1 <- tgrid(0,24,4)

##' 
##' Use the `c` operator to combine simpler designs into more complicated designs.
##' 
day1 <- c(peak1,sparse1)

##' Check this by calling `stime`
stime(day1)

##' Pass this object in to `mrgsim` as `tgrid`.  It will override the default `start/end/delta/add` sequence.
#+
mod %>% 
  mrgsim(tgrid=day1) %>%
  plot(type='b')


##' 
##' Now, look at both day 1 and day 10
##' 
##' Adding a number to a `tgrid` object will offset those times by that amount.  
##' 
##' 
des <- c(day1, day1+10*24)
#+
mod %>% 
  mrgsim(tgrid=des) %>%
  plot(type='b')


##' Pick up day 5 as well
des <- c(des, day1+5*24)
#+
mod %>% 
  mrgsim(tgrid=des) %>%
  plot(type='b')


##' 
##' #Assign different designs to different individuals
##' 
##' First, make an `idata` data set and include a column grouping individuals by design
##' 
##' 

idata <- expand.idata(ID=1:10, GRP=1:3)
#+
idata %>% count(GRP)

##' 
##' We have 3 groups so we need to provide 3 designs
##' 

des1 <- tgrid(0,24,0.1)
des2 <- des
des3 <- c(day1, day1+10*24)



#+
set.seed(2223)
#+ fig.height=8
mod %>%
  idata_set(idata) %>%
  omat(dmat(0.1,0.1,0.1,0.1)) %>%
  carry.out(GRP) %>%
  design(GRP,des1,des2,des3) %>%
  mrgsim %>%
  plot(CP~time|factor(GRP), scales="free", layout=c(1,3))


#+
sessionInfo()
