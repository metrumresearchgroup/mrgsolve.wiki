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
    .   0.012   0.000   0.012

    print(sum)

    .        ID              time        EWT                 WT           
    .  Min.   :  1.00   Min.   :0   Min.   :-5.44507   Min.   :    0.302  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-1.62534   1st Qu.:   13.781  
    .  Median : 50.50   Median :0   Median :-0.04298   Median :   67.056  
    .  Mean   : 50.50   Mean   :0   Mean   : 0.12301   Mean   : 1041.908  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 1.46892   3rd Qu.:  304.144  
    .  Max.   :100.00   Max.   :0   Max.   : 5.83228   Max.   :23879.536

### Simulate with `simeta`

    system.time({
      out <- mod %>% mrgsim(nid=100, end=-1, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.008   0.000   0.009

    print(sum)

    .        ID              time        EWT                  WT       
    .  Min.   :  1.00   Min.   :0   Min.   :-0.153723   Min.   :60.03  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-0.075802   1st Qu.:64.89  
    .  Median : 50.50   Median :0   Median :-0.012398   Median :69.14  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.005841   Mean   :69.80  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 0.057877   3rd Qu.:74.17  
    .  Max.   :100.00   Max.   :0   Max.   : 0.132683   Max.   :79.93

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
    .   0.013   0.000   0.013

    print(sum)

    .        ID         time            CENT              CP          
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   :-15.9222  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: -4.0408  
    .  Median :1   Median :23.50   Median : 29.38   Median :  0.7954  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   :  0.3722  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.:  4.7011  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   : 14.0370

### Simulate with `simeps`

    system.time({
      out <- mod %>% ev(amt=100) %>% mrgsim(end=48, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.011   0.000   0.010

    print(sum)

    .        ID         time            CENT              CP         
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   : 0.2644  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: 2.7081  
    .  Median :1   Median :23.50   Median : 29.38   Median : 5.3704  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   : 6.2194  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.: 8.3966  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   :19.0057
