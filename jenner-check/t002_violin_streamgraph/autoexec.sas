options obs=100;

/* Sample density grid in the (groupVar, value, density) shape PROC KDE
   produces, stacked across three groups. The driver builds kdeStack from
   PROC KDE output; here it is provided inline so the stream-graph step runs
   standalone. */
data kdeStack;
    infile datalines;
    input groupVar value density;
    datalines;
1 10 0.005
1 20 0.030
1 30 0.060
1 40 0.030
1 50 0.005
2 10 0.004
2 20 0.020
2 30 0.055
2 40 0.040
2 50 0.010
3 10 0.002
3 20 0.012
3 30 0.045
3 40 0.050
3 50 0.020
;
run;

proc sql noprint;
    select min(value), max(value) into :minValue, :maxValue from kdeStack;
quit;

data kdeStack;
    set kdeStack;
    minValue = &minValue;
    maxValue = &maxValue;
run;

proc sort data=kdeStack; by value groupVar; run;
