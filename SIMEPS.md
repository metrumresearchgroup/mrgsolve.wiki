```r
library(mrgsolve)


code <- '
$PLUGIN Rcpp
$PARAM CL = 1, V=30
$CMT CENT
$PKMODEL ncmt=1

$SIGMA
0.0012 0.2

$TABLE
double CP = (CENT/V)*(1+EPS(1)) + EPS(2);

CP = CP < 0.001 ? -99 : CP;

int i = 0;
while(CP < 0  & i < 100) {
  //report("Re-simulating EPS");
  double EPS1 = R::rnorm(0.0,1); 
  double EPS2 = R::rnorm(0.0,1);
  CP = CP*(1+EPS1)+EPS2;
  //if(i > 99) report("Couldnt find positive concentration.");
  ++i;
}
$CAPTURE CP 
'

mod <- mcode_cache("foo", code, soloc=getwd())

out <- mrgsim(mod,events=ev(amt=100), end=240)

plot(out)

summary(out$CP)
```

