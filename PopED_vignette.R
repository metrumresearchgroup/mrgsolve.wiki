##' ---
##' title: "Using PopED to optimize with mrgsim"
##' author: "Curtis Johnston"
##' output: 
##'   md_document
##' ---
##' 

#+ message=FALSE, echo=FALSE
#setwd("/data/internal/TGI/Vignette_MRGsolve_PopED/")
#.libPaths("../../lib2")

##' Revision history:
##' 
##' * curtisj: origin vignette (2015-03-17)
##' * kyleb: updated `mrgsolve` elements for `0.6.1` + some changes to `R` coding (2016-05-16)
##'

##' 
##' Load mrgsolve and PopED packages
##' 

#+ message=FALSE, echo=TRUE
library(mrgsolve)
library(PopED)


#+ message=FALSE, echo=FALSE
library(knitr)

opts_chunk$set(comment='.', fig.align="center", 
               fig.width=6, fig.height=4, 
               fig.path="img/PopEDwiki-")


##' 
##' # **Model**
##' 
##'
##' 
##' * 1 compartment PK model with oral dosing
##' * Note: we could also now write this model with `$PKMODEL`
##' 
##' 
##' 

code <- '
$PARAM CL=0.02, VC=0.5, KA=0.9
$CMT GUT CENT
$ODE
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;
$TABLE table(CP)  = CENT/VC;
'

##' 
##' Compile and load the model with `mcode`
##' 

#+ message=FALSE
moda <- mcode("optim", code)

##'
##'
##'
##' This option is used to make this script run fast but without convergence. 
##' This allows you to easily see how things work 
##' without waiting for more extended periods of time. Change to `FALSE` if you want to run 
##' each function so that the solutions have converged.

fast <- TRUE 

iNumSimulations <- ifelse(fast,5,100)
EAStepSize <- ifelse(fast,40,1)
rsit <- ifelse(fast,3,300)
sgit <- ifelse(fast,3,150)
ls_step_size <- ifelse(fast,3,50)
iter_max <- ifelse(fast,1,10)

##'
##' # **Define the ODE function using mrgsim**
##' 

ff <- function(model_switch, xt, p, poped.db){
  times_xt <- drop(xt)  
  dose_times <- seq(from=0,to=max(times_xt),by=p[["TAU"]])
  time <- sort(unique(c(times_xt,dose_times)))
  is.dose <- time %in% dose_times
  
  data <- 
    dplyr::data_frame(ID = 1,
                      time = time,
                      amt = ifelse(is.dose,p[["DOSE"]], 0), 
                      cmt = ifelse(is.dose, 1, 0), 
                      evid = cmt,
                      CL = p[["CL"]], VC = p[["VC"]], KA = p[["KA"]])
  
  out <- mrgsim(moda, data=data, maxsteps=10000)
  
  y <-  out$CP
  
  y <- y[match(times_xt,out$time)]
  
  return(list(y=matrix(y,ncol=1),poped.db=poped.db))
  
}



##'
##'
##'
##' # **Define the parameters**
##' 

sfg <- function(x,a,bpop,b,bocc){
  parameters=c( CL=bpop[1]*exp(b[1]),
                VC=bpop[2]*exp(b[2]),
                KA=bpop[3]*exp(b[3]),
                DOSE=a[1],
                TAU=a[2])
  return( parameters ) 
}

##'
##' # **Define the residual error component**
##' 

feps <- function(model_switch,xt,parameters,epsi,poped.db){
  returnArgs <- do.call(poped.db$model$ff_pointer,list(model_switch,xt,parameters,poped.db)) 
  y <- returnArgs[[1]]
  poped.db <- returnArgs[[2]]
  
  y = y*(1+epsi[,1])+epsi[,2]
  
  return(list( y= y,poped.db =poped.db )) 
}

##'
##'
##'
##' # **Define the PopED database**
##' 

poped.db <- create.poped.database(ff_file="ff",
                                  fg_file="sfg",
                                  fError_file="feps",
                                  bpop=c(CL=3.75, VC=72.8, KA=0.25), 
                                  notfixed_bpop=c(1,1,1),
                                  d=c(CL=0.25^2, VC=0.09, KA=0.09),
                                  notfixed_d = c(1,1,1),
                                  sigma=c(0.04,5e-6),
                                  notfixed_sigma=c(0,0),
                                  m=2,
                                  groupsize=20,
                                  xt=c( 1,2,8,240,245), 
                                  minxt=c(0,0,0,240,240), 
                                  maxxt=c(10,15,100,248,248), 
                                  bUseGrouped_xt=1,          
                                  a=cbind(c(20,40),c(24,24)), 
                                  maxa=c(200,24), 
                                  mina=c(0,24))   

##'
##'
##' 
##' # **Create plot of model without variability**
##' 

plot_model_prediction(poped.db)


##'
##'
##'
##' # **Create plot of model with variability**
##' 

plot_model_prediction(poped.db,IPRED=TRUE,IPRED.lines=FALSE, IPRED.lines.pctls=FALSE,
                      DV=TRUE, DV.lines=FALSE, DV.points=FALSE, separate.groups=TRUE, PRED=TRUE,
                      sample.times = TRUE, sample.times.IPRED = FALSE, sample.times.DV = FALSE)

##'
##'
##'
##' # **Evaluate the FIM**
##' 

FIM <- evaluate.fim(poped.db, fim.calc.type = 1, deriv.type = 1) 
#+ comment="."
FIM
#+ comment="."
det(FIM)
#+ comment="."
get_rse(FIM,poped.db)

##'
##'
##'
##' # **Optimize sample times**
##' 

#+ comment="."
# output <- poped_optimize(poped.db,opt_xt=T,
#                          rsit=rsit,sgit=sgit,ls_step_size=ls_step_size,
#                          iter_max=iter_max)
# 
