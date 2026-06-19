/* Quartile-band assignment, derived from RhoInc/sas-violinPlot
   src/violinPlot.sas (the "Merge input data and stats to assign quartiles"
   PROC SQL block). The macro classifies each outcome value into one of four
   density quartiles per group using a CASE expression keyed off the group's
   P25 / median / P75. This bundle runs that classification against
   SASHELP.CARS, the data its test driver uses. */

/* Build groupVar exactly as the macro does: a sequential integer per group. */
proc sort
    data = sashelp.cars (where = (cylinders in (4 6 8)))
    out  = sorted;
    by Cylinders Horsepower;
run;

data inputData;
    set sorted;
    by Cylinders;
    retain groupVar 0;
    if first.Cylinders then groupVar + 1;
run;

proc means noprint nway data = inputData;
    class  groupVar;
    var    Horsepower;
    output out = statistics
        mean = mean p25 = quartile1 median = median p75 = quartile3;
run;

proc sql;
    create table inputDataStatistics as
        select a.Cylinders,
               a.groupVar,
               a.Horsepower,
               case when                  a.Horsepower le b.quartile1 then  25 + 100*b.groupVar
                    when b.quartile1 lt a.Horsepower le b.median       then  50 + 100*b.groupVar
                    when b.median    lt a.Horsepower le b.quartile3    then  75 + 100*b.groupVar
                                                                       else 100 + 100*b.groupVar
                end as quartile
            from    inputData a
                inner join
                    statistics b
                on a.groupVar = b.groupVar
        order by a.groupVar, a.Horsepower;
quit;

title 'Outcome values classified into density quartiles per group';
proc freq data = inputDataStatistics;
    tables groupVar*quartile / norow nocol nopercent;
run;
