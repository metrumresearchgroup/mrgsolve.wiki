simeta and simeps
=================

-   These functions re-simulate `ETA` or `EPS` values inside your model

**NOTE** This is a change to previous implementation; the interface is
simpler and better performance

    library(mrgsolve)

    ## mrgsolve: Community Edition

    ## www.github.com/metrumresearchgroup/mrgsolve

`simeps` example
----------------

-   Just call `simeta` with no arguments
-   No plugin required

<!-- -->

    code <- '
    $PARAM TVCL = 1, TVWT = 70, FLAG=0

    $MAIN 
    capture WT = TVWT*exp(EWT);
    int i = 0;

    while((WT < 60) || (WT > 80)) {
      if(FLAG ==0) break;
      simeta();
      WT = TVWT*exp(EWT);
      if(i > 100) break;
      ++i;
    }

    $OMEGA @labels EWT
    4

    $CAPTURE EWT WT
    '

    mod <- mcode("simeta", code)

    ## Compiling simeta ...

    ## done.

### Simulate without `simeta`

    system.time({
      out <- mod %>% mrgsim(nid=100, end=-1)
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.013   0.000   0.013

    print(sum)

    .        ID              time        EWT                WT          
    .  Min.   :  1.00   Min.   :0   Min.   :-6.4646   Min.   :   0.109  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-1.8678   1st Qu.:  10.827  
    .  Median : 50.50   Median :0   Median :-0.4435   Median :  45.284  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.3376   Mean   : 352.953  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 1.3184   3rd Qu.: 261.628  
    .  Max.   :100.00   Max.   :0   Max.   : 4.5342   Max.   :6520.227

### Simulate with `simeta`

    system.time({
      out <- mod %>% mrgsim(nid=100, end=-1, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.008   0.000   0.008

    print(sum)

    .        ID              time        EWT                 WT       
    .  Min.   :  1.00   Min.   :0   Min.   :-0.14750   Min.   :60.40  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-0.07175   1st Qu.:65.15  
    .  Median : 50.50   Median :0   Median :-0.00439   Median :69.69  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.01058   Mean   :69.46  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 0.04352   3rd Qu.:73.11  
    .  Max.   :100.00   Max.   :0   Max.   : 0.13324   Max.   :79.98

`simeps` exmaple
----------------

-   Just call `simeps` with no arguments
-   No plugin required

<!-- -->

    code <- '
    $PARAM CL = 1, V = 20, FLAG=0

    $CMT CENT

    $SIGMA 50

    $PKMODEL ncmt=1

    $TABLE
    capture CP = CENT/V + EPS(1);

    while(CP < 0 && FLAG > 0) {
      simeps();
      CP = CENT/V + EPS(1);
    }

    '

    mod <- mcode("simeps", code)

    . Compiling simeps ...

    . done.

### Simulate without `simeps`

    system.time({
      out <- mod %>% ev(amt=100) %>% mrgsim(end=48)
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.012   0.000   0.012

    print(sum)

    .        ID         time            CENT              CP         
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   :-15.053  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: -2.577  
    .  Median :1   Median :23.50   Median : 29.38   Median :  3.621  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   :  2.889  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.:  8.023  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   : 20.812

### Simulate with `simeps`

    system.time({
      out <- mod %>% ev(amt=100) %>% mrgsim(end=48, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.012   0.000   0.012

    print(sum)

    .        ID         time            CENT              CP         
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   : 0.5029  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: 3.9902  
    .  Median :1   Median :23.50   Median : 29.38   Median : 6.6699  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   : 7.0455  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.: 8.5402  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   :19.6676
