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
      if(FLAG ==0 || (++i > 100)) break;
      simeta();
      WT = TVWT*exp(EWT);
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
    .   0.015   0.000   0.015

    print(sum)

    .        ID              time        EWT                 WT          
    .  Min.   :  1.00   Min.   :0   Min.   :-5.12131   Min.   :    0.42  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-1.34767   1st Qu.:   18.20  
    .  Median : 50.50   Median :0   Median : 0.03694   Median :   72.63  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.11943   Mean   :  952.42  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 0.75081   3rd Qu.:  148.33  
    .  Max.   :100.00   Max.   :0   Max.   : 6.12539   Max.   :32012.67

### Simulate with `simeta`

    system.time({
      out <- mod %>% mrgsim(nid=100, end=-1, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.008   0.000   0.007

    print(sum)

    .        ID              time        EWT                   WT       
    .  Min.   :  1.00   Min.   :0   Min.   :-0.1496564   Min.   :60.27  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-0.0651524   1st Qu.:65.58  
    .  Median : 50.50   Median :0   Median :-0.0045190   Median :69.68  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.0008485   Mean   :70.18  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 0.0709894   3rd Qu.:75.15  
    .  Max.   :100.00   Max.   :0   Max.   : 0.1315246   Max.   :79.84

`simeps` example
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

    int i = 0;
    while(CP < 0 && FLAG > 0) {
      if(++i > 100) break;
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
    .   0.014   0.000   0.013

    print(sum)

    .        ID         time            CENT              CP         
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   :-20.441  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: -4.901  
    .  Median :1   Median :23.50   Median : 29.38   Median :  2.147  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   :  1.733  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.:  8.047  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   : 22.592

### Simulate with `simeps`

    system.time({
      out <- mod %>% ev(amt=100) %>% mrgsim(end=48, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.015   0.000   0.015

    print(sum)

    .        ID         time            CENT              CP         
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   : 0.1792  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: 3.0400  
    .  Median :1   Median :23.50   Median : 29.38   Median : 6.8098  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   : 6.9620  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.: 8.7540  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   :25.0778
