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

    .        ID              time        EWT                  WT          
    .  Min.   :  1.00   Min.   :0   Min.   :-5.573663   Min.   :   0.266  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-1.747689   1st Qu.:  12.259  
    .  Median : 50.50   Median :0   Median : 0.003812   Median :  70.271  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.124059   Mean   : 394.958  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 1.351982   3rd Qu.: 271.097  
    .  Max.   :100.00   Max.   :0   Max.   : 4.481787   Max.   :6187.473

### Simulate with `simeta`

    system.time({
      out <- mod %>% mrgsim(nid=100, end=-1, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.009   0.000   0.009

    print(sum)

    .        ID              time        EWT                 WT       
    .  Min.   :  1.00   Min.   :0   Min.   :-0.14905   Min.   :60.31  
    .  1st Qu.: 25.75   1st Qu.:0   1st Qu.:-0.08674   1st Qu.:64.18  
    .  Median : 50.50   Median :0   Median :-0.01334   Median :69.07  
    .  Mean   : 50.50   Mean   :0   Mean   :-0.01882   Mean   :68.91  
    .  3rd Qu.: 75.25   3rd Qu.:0   3rd Qu.: 0.03763   3rd Qu.:72.68  
    .  Max.   :100.00   Max.   :0   Max.   : 0.13222   Max.   :79.90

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
    .   0.013   0.001   0.014

    print(sum)

    .        ID         time            CENT              CP          
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   :-12.4601  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: -3.0485  
    .  Median :1   Median :23.50   Median : 29.38   Median :  0.9658  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   :  1.6356  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.:  6.7155  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   : 18.5787

### Simulate with `simeps`

    system.time({
      out <- mod %>% ev(amt=100) %>% mrgsim(end=48, param=list(FLAG=1))
      sum <- summary(out)
    })

    .    user  system elapsed 
    .   0.011   0.000   0.010

    print(sum)

    .        ID         time            CENT              CP          
    .  Min.   :1   Min.   : 0.00   Min.   :  0.00   Min.   : 0.02032  
    .  1st Qu.:1   1st Qu.:11.25   1st Qu.: 15.93   1st Qu.: 1.97358  
    .  Median :1   Median :23.50   Median : 29.38   Median : 4.48608  
    .  Mean   :1   Mean   :23.52   Mean   : 37.47   Mean   : 5.71371  
    .  3rd Qu.:1   3rd Qu.:35.75   3rd Qu.: 54.21   3rd Qu.: 9.12019  
    .  Max.   :1   Max.   :48.00   Max.   :100.00   Max.   :19.28101
