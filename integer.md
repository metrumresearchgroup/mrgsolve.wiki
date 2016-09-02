-   [Integer division in `C++`](#integer-division-in-c)
    -   [Compile the model, run and arrange
        results](#compile-the-model-run-and-arrange-results)
    -   [The results](#the-results)
    -   [Conclusions](#conclusions)

Integer division in `C++`
=========================

    library(mrgsolve)
    library(dplyr)
    library(knitr)
    opts_chunk$set(comment='.')

Create an `mrgsolve` model to illustrate the consequences of dividing
two integers in `C++`

-   `int` creates integer variable
-   `double` creates double precision variables
-   `mrgsolve` parameters are `doubles`

<!-- -->

    code <- '
    $PARAM p = 12.0, J = 7/6

    $TABLE
    double d = 1.1;
    int i = 5;
    int ii  = 3;

    double A = d/i;
    double B = i/ii;
    double C = p/i;
    double D = p/5.6;
    double E = p/7;
    double F = 7/6;
    double G = 7.0/6.0;
    double H = 7.1/5;
    double I = d + 9;


    $CAPTURE >> annotated=TRUE
    A: double divided by integer [0.22]
    B: integer divided by integer [1.666667]
    C: parameter divided by integer [2.4]
    D: parameter divided by double literal [2.142857]
    E: parameter divided by integer literal [1.714286]
    F: integer literal divided by integer literal [1.166667]
    G: double literal divided by double literal [1.166667]
    H: double literal divided by integer literal [1.42]
    I: add double and integer literal [10.1]
    J: parameter set to 7/6 [1.166667]

    '

Compile the model, run and arrange results
------------------------------------------

The results
-----------

    df %>% 
      mutate(C_result=value) %>% 
      kable

<table>
<thead>
<tr class="header">
<th align="left">name</th>
<th align="left">descr</th>
<th align="left">R_result</th>
<th align="right">C_result</th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td align="left">A</td>
<td align="left">double divided by integer</td>
<td align="left">0.22</td>
<td align="right">0.220000</td>
</tr>
<tr class="even">
<td align="left">B</td>
<td align="left">integer divided by integer</td>
<td align="left">1.666667</td>
<td align="right">1.000000</td>
</tr>
<tr class="odd">
<td align="left">C</td>
<td align="left">parameter divided by integer</td>
<td align="left">2.4</td>
<td align="right">2.400000</td>
</tr>
<tr class="even">
<td align="left">D</td>
<td align="left">parameter divided by double literal</td>
<td align="left">2.142857</td>
<td align="right">2.142857</td>
</tr>
<tr class="odd">
<td align="left">E</td>
<td align="left">parameter divided by integer literal</td>
<td align="left">1.714286</td>
<td align="right">1.714286</td>
</tr>
<tr class="even">
<td align="left">F</td>
<td align="left">integer literal divided by integer literal</td>
<td align="left">1.166667</td>
<td align="right">1.000000</td>
</tr>
<tr class="odd">
<td align="left">G</td>
<td align="left">double literal divided by double literal</td>
<td align="left">1.166667</td>
<td align="right">1.166667</td>
</tr>
<tr class="even">
<td align="left">H</td>
<td align="left">double literal divided by integer literal</td>
<td align="left">1.42</td>
<td align="right">1.420000</td>
</tr>
<tr class="odd">
<td align="left">I</td>
<td align="left">add double and integer literal</td>
<td align="left">10.1</td>
<td align="right">10.100000</td>
</tr>
<tr class="even">
<td align="left">J</td>
<td align="left">parameter set to 7/6</td>
<td align="left">1.166667</td>
<td align="right">1.166667</td>
</tr>
</tbody>
</table>

Conclusions
-----------

-   Writing numbers in `C++` like `9` or `1` result in `integer`
    literals
-   Writing numbers in `C++` like `9.0` or `1.0` or `9.333` result in
    `double` literals
-   Dividing two `integer`s (literal or not) results in an `integer`
    -   This may not be what you are intending and the result may be
        different that what you see in `R`
-   Dividing and `integer` by `double` or `double` by `integer` results
    in `double`
-   In `mrgsolve`, parameter values are coded to be `double`s
-   It is considered safe practice to include one decimal place when
    using literal numbers that are intended to be `double` precision
    -   For example, it is safer to write `DAY/24.0` rather than
        `DAY/24`
-   Expressions entered in `$PARAM` always get evaluated by the `R`
    intepreter; expect the `R` result
