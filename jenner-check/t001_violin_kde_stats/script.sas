/* Derived from RhoInc/sas-violinPlot src/violinPlot.sas (Statistics section).
   The violinPlot macro describes each outcome's distribution two ways:
     - PROC KDE estimates the probability-density "violin" curve, and
     - PROC MEANS computes the box-and-whisker quartile statistics
       (mean, P25, median, P75).
   This bundle runs that statistics pipeline on SASHELP.CARS -- the same data
   the library's test/runViolinPlot.sas driver uses -- restricted to the
   4/6/8-cylinder cars the driver selects. */

proc sort
    data = sashelp.cars (where = (cylinders in (4 6 8)))
    out  = inputData;
    by Cylinders Horsepower;
run;

/* Kernel density estimation -- the "violin" curve */
proc kde
    data = inputData;
    univar Horsepower / noprint
        out = KDE;
run;

/* Descriptive statistics -- the box-and-whisker quartiles, per group */
proc means noprint nway
    data = inputData;
    class  Cylinders;
    var    Horsepower;
    output
        out    = statistics
        mean   = mean
        p25    = quartile1
        median = median
        p75    = quartile3;
run;

title 'Quartile statistics per cylinder group (box-and-whisker inputs)';
proc print data = statistics noobs label;
    var Cylinders mean quartile1 median quartile3;
    label mean='Mean' quartile1='First Quartile' median='Median' quartile3='Third Quartile';
run;

title 'Kernel density estimate grid (violin curve) -- summary';
proc means data = KDE n min max mean maxdec=4;
    var value density;
run;
