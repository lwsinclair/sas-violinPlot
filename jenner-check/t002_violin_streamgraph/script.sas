/* Stream-graph data preparation, lifted verbatim from
   RhoInc/sas-violinPlot test/runViolinPlot.sas (Stream graph section).
   It stacks three groups' kernel-density curves into cumulative lower/upper
   bands so PROC SGPLOT BAND can draw a streamgraph. The input kdeStack here
   is a small density grid in the same (groupVar, value, density) shape the
   driver's PROC KDE produces. */

data streamGraph;
    set kdeStack;
    by value;

    retain density1-density3;
    select (groupVar);
            when (1) density1 = density;
            when (2) density2 = density;
            when (3) density3 = density;
        otherwise;
    end;

    if value = minValue or value = maxValue then call missing(density1, density2, density3);

    if groupVar = 1 then do;
        lower = 0;
        upper = density;
    end;
    else if groupVar = 2 then do;
        lower = max(0, density1);
        upper = density + lower;
    end;
    else if groupVar = 3 then do;
        lower = max(0, density1) + max(0, density2);
        upper = density + lower;
    end;
run;

title 'Stacked density bands for the stream graph';
proc print data = streamGraph noobs;
    var value groupVar density lower upper;
run;
