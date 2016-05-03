##' ---
##' title: "A really simple estimation model in R"
##' author: "Metrum Research Group, LLC"
##' date: ""
##' output:
##'   md_document:
##'     variant: markdown_github
##' ---

##' # This is just an example
##' 
##' * Don't use `R` + `mrgsolve` to fit PK models like this when you have an alternative (like NONMEM).
##' * For the optimizer, see https://cran.r-project.org/web/packages/minqa/ ; it's the one we use most
##' 


#+ message=FALSE
library(dplyr)
library(magrittr)
library(mrgsolve)
library(ggplot2)

#+ echo=FALSE
library(knitr)
opts_chunk$set(comment=".", fig.path="img/simplefit-")


##' # PK model
code <- '
$GLOBAL
#define CP (CENT/VC)
$PARAM CL = 0.1, VC=0.2, KA=1
$CMT GUT CENT
$ODE 
dxdt_GUT = -KA*GUT;
dxdt_CENT = KA*GUT - (CL/VC)*CENT;
$CAPTURE CP
'
##' Load and compile
#+ message=FALSE
mod <- mread("pkfit", tempdir(),code)


##' # Fit ID 3 from `exTheoph`
data(exTheoph)
df <- exTheoph %>% filter(ID==3)
obs <- df %>% filter(evid==0)


##' # A function to pass to `optim`
##' 
##' * First argument is the proposed parameters
##' * `pred` is logical; if `TRUE` the function just returns the prediction
##' 
pred <- function(pars,pred=FALSE) {
 
  ##' Get out of log domain
  pars %<>% lapply(exp)
  names(pars) <- names(theta)
  
  ##' Get out with only the predicted
  if(pred) return(mod %>% param(pars) %>% data_set(df) %>% mrgsim %>% as.tbl)
  
  ##' Get a prediction
  out <- 
    mod %>% 
    param(pars) %>%
    data_set(df) %>%
    obsonly %>%
    mrgsim(end=-1)
  
  ##' Maximum likelihood
  return(-1*sum(dnorm(log(obs$conc),
                      log(out$CP), 
                      sqrt(pars$sigma2), log=TRUE)))
  
  ## or OLS below ... but drop sigma2
  #return(sum((out$CP - obs$conc)^2))
  ## 
  
}

##' # Initial estimates, on log scale
theta <- log(c(CL=0.1, VC=1,KA=0.3,sigma2=1))
#+
theta

##' # Optimize
fit <- optim(theta,pred, method="Nelder")

fit
##' OFV for initials and final
pred(theta)
pred(fit$par)
##' Final estimates
exp(fit$par)



##' # Get the prediction
df$PRED <- pred(fit$par, pred=TRUE)$CP 
df$INIT <- pred(theta,   pred=TRUE)$CP

##' Plot
ggplot(data=df) +
  geom_line(aes(time,INIT), col="darkgreen", lty=2,lwd=1) + 
  geom_line(aes(time,PRED), col="firebrick", lwd=1) +
  geom_point(aes(time,conc)) + ylab("Concentration") 
  

##' # `sessionInfo`
sessionInfo()
