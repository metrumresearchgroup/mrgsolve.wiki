##' ---
##' output: md_document
##' ---

##'
##' #simeta and simeps
##'
##' - These functions re-simulate `ETA` or `EPS` values inside your model
##'
##'


##' __NOTE__ This is a change to previous implementation; the
##' interface is simpler and better performance

#+
library(mrgsolve)
#+


##' ## `simeps` example
##'
##' - Just call `simeta` with no arguments
##' - No plugin required
##'
##'

code <- '
$PARAM TVCL = 1, TVWT = 70, FLAG=0

$MAIN
capture WT = TVWT*exp(EWT);

int i = 0;

while((WT < 60) || (WT > 80)) {
  if(FLAG ==0 || (++i > 100)) break;
  simeta();
  WT = TVWT*exp(EWT);
}

$OMEGA @labels EWT
4

$CAPTURE EWT WT
'



Simulation-based cut point selection and regimen evaluation for patients with high vedolizumab clearance.

#+
mod <- mcode("simeta", code)

##' ### Simulate without `simeta`
#+ comment='.'
system.time({
  out <- mod %>% mrgsim(nid=100, end=-1)
  sum <- summary(out)
})

#+ comment='.'
print(sum)

##' ### Simulate with `simeta`
#+ comment='.'
system.time({
  out <- mod %>% mrgsim(nid=100, end=-1, param=list(FLAG=1))
  sum <- summary(out)
})
#+ comment='.'
print(sum)

##'
##' ## `simeps` example
##'
##' - Just call `simeps` with no arguments
##' - No plugin required
##'
##'

code <- '
$PARAM CL = 1, V = 20, FLAG=0

$CMT CENT

$SIGMA 50

$PKMODEL ncmt=1

$TABLE
capture CP = CENT/V + EPS(1);

int i = 0;
while(CP < 0 && FLAG > 0) {
  if(++i > 100) break;
  simeps();
  CP = CENT/V + EPS(1);
}

'

#+ comment='.'
mod <- mcode("simeps", code)

##' ### Simulate without `simeps`
#+ comment='.'
system.time({
  out <- mod %>% ev(amt=100) %>% mrgsim(end=48)
  sum <- summary(out)
})

#+ comment='.'
print(sum)

##' ### Simulate with `simeps`

#+ comment='.'
system.time({
  out <- mod %>% ev(amt=100) %>% mrgsim(end=48, param=list(FLAG=1))
  sum <- summary(out)
})

#+ comment='.'
print(sum)
