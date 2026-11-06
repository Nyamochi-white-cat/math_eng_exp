# Run from nla/: gnuplot main.gp
# Plot assignment 1–7 results from saved experiment data.
reset
prep_output = system("python3 report/results.py")
if (GPVAL_SYSTEM_ERRNO != 0) {
    print sprintf("report/results.py failed (status %d): %s", GPVAL_SYSTEM_ERRNO, GPVAL_SYSTEM_ERRMSG)
    exit status 1
}
print prep_output

system "mkdir -p figure"

# Report dimension-dependence figures. results.py prepares the fixed-schema
# point and summary files; gnuplot owns the plot definitions and PNG output.
set encoding utf8
set datafile missing 'nan'
set style line 1 lc rgb '#0072B2' pt 7 lw 1.5
set style line 2 lc rgb '#D55E00' pt 5 lw 1.5
set style line 3 lc rgb '#A51C30' pt 2 ps 1.2 lw 2
set style line 4 lc rgb '#A51C30' pt 9 ps 1.2 lw 2
set grid xtics ytics back lc rgb '#DDDDDD'
set logscale xy
set format x '%g'
set format y '10^{%L}'
set tics out
set border 3
set xtics nomirror
set ytics nomirror
positive(v) = v > 0 ? v : 1/0
jitter(n,k,offset) = n*exp(offset+0.08*(k/99.0-0.5))
plot_task(series) = figure == 3 ? series : (figure == 5 ? series+3 : (figure == 7 ? series+5 : figure))
series_offset(series) = series_count == 1 ? 0 : (series == 1 ? -0.075 : 0.075)
series_name(series) = figure == 1 ? 'Gaussian elimination' : \
    (figure == 2 ? 'LU solve' : (figure == 3 ? \
    (series == 1 ? 'Gaussian elimination' : 'LU solve') : \
    (figure == 4 ? 'Power method' : (figure == 5 ? \
    (series == 1 ? 'Power method' : 'Hybrid method') : \
    (figure == 7 && series == 2 ? 'Shifted QR + deflation' : 'Unshifted QR')))))
raw_plot(task,rawcol,style,offset) = sprintf( \
    "'report/generated/task%d_points.dat' using (jitter($1,$2,%.5f)):($8==1 ? positive(column(%d)) : 1/0) with points ls %d ps 0.28 notitle", \
    task, offset, rawcol, style)
summary_plot(task,medcol,style,offset,name) = sprintf( \
    "'report/generated/task%d_summary.dat' using ($1*exp(%.5f)):(positive(column(%d))):(positive(column(%d))):(positive(column(%d))) with yerrorlines ls %d ps 0.7 title '%s'", \
    task, offset, medcol, medcol+1, medcol+2, style, name)
failure_plot(rawcol,style,offset) = sprintf( \
    "'report/generated/task6_points.dat' using (jitter($1,$2,%.5f)):($8==0 ? positive(column(%d)) : 1/0) with points ls %d ps 1.2 notitle", \
    offset, rawcol, style)
metric_title(metric) = metric == 0 ? 'Residual norm' : \
    (metric == 1 ? 'Relative error' : (metric == 2 ? 'Eigenvector error' : \
    (metric == 3 ? 'Time' : 'Iterations')))
metric_ylabel(figure,metric) = metric == 0 ? \
    (figure >= 6 ? 'Maximum residual norm' : 'Residual norm') : \
    (metric == 1 ? (figure <= 3 ? 'Relative solution error' : \
    (figure >= 6 ? 'Maximum relative eigenvalue error' : 'Relative eigenvalue error')) : \
    (metric == 2 ? 'Relative eigenvector error' : \
    (metric == 3 ? 'Solve time / ms' : 'Iteration count K')))

do for [figure=1:7] {
    if (figure <= 3) {
        rows = 3
        columns = 1
        metric_count = 3
        series_count = figure == 3 ? 2 : 1
        set terminal pngcairo enhanced size 1188,1188 font 'Helvetica,18'
        set xrange [74.07407407407408:1080.0]
        set xtics ('100' 100,'200' 200,'400' 400,'800' 800)
    } else if (figure == 4) {
        rows = 3
        columns = 2
        metric_count = 5
        series_count = 1
        set terminal pngcairo enhanced size 1188,1440 font 'Helvetica,18'
        set xrange [37.03703703703704:540.0]
        set xtics ('50' 50,'100' 100,'200' 200,'400' 400)
    } else if (figure == 5) {
        rows = 2
        columns = 2
        metric_count = 4
        series_count = 2
        set terminal pngcairo enhanced size 1188,1080 font 'Helvetica,18'
        set xrange [37.03703703703704:540.0]
        set xtics ('50' 50,'100' 100,'200' 200,'400' 400)
    } else if (figure == 6) {
        rows = 2
        columns = 2
        metric_count = 4
        series_count = 1
        set terminal pngcairo enhanced size 1188,1080 font 'Helvetica,18'
        set xrange [7.4074074074074066:108.0]
        set xtics ('10' 10,'20' 20,'40' 40,'80' 80)
    } else {
        rows = 3
        columns = 1
        metric_count = 3
        series_count = 2
        set terminal pngcairo enhanced size 1188,1188 font 'Helvetica,18'
        set xrange [7.4074074074074066:108.0]
        set xtics ('10' 10,'20' 20,'40' 40,'80' 80)
    }

    set output sprintf('figure/assignment%d.png', figure)
    set multiplot layout rows,columns rowsfirst margins 0.13,0.98,0.09,0.91 spacing 0.15,0.16
    legend_columns = figure >= 6 ? (figure == 6 ? 2 : 3) : series_count
    do for [panel=0:metric_count-1] {
        metric = panel
        if ((figure <= 3 || figure == 7) && panel == 2) { metric = 3 }
        if (figure == 6 && panel >= 2) { metric = panel+1 }
        set title sprintf('(%s) %s', word('a b c d e',panel+1), metric_title(metric))
        set ylabel metric_ylabel(figure,metric)
        set autoscale y
        if (panel+columns >= metric_count) {
            set xlabel 'Matrix dimension n'
        } else {
            unset xlabel
        }
        if (panel == 0) {
            set key at screen 0.54,0.99 center top horizontal columns legend_columns nobox font ',16'
        } else {
            unset key
        }

        rawcol = metric+3
        medcol = 2+3*metric
        plot_command = ''
        do for [series=1:series_count] {
            task = plot_task(series)
            offset = series_offset(series)
            style = series
            if (series > 1) { plot_command = plot_command . ', ' }
            plot_command = plot_command . raw_plot(task,rawcol,style,offset)
        }
        do for [series=1:series_count] {
            task = plot_task(series)
            offset = series_offset(series)
            style = series
            plot_command = plot_command . ', ' . \
                summary_plot(task,medcol,style,offset,series_name(series))
        }
        if (figure >= 6 && panel == 0) {
            plot_command = plot_command . ", 1/0 with points ls 3 title 'Limit reached'"
        }
        if (figure >= 6 && metric == 3) {
            plot_command = plot_command . ', ' . failure_plot(rawcol,3,figure == 7 ? -0.075 : 0)
        }
        if (figure == 6 && metric == 4) {
            plot_command = plot_command . ', ' . failure_plot(rawcol,4,0)
        }
        eval sprintf('plot %s', plot_command)
    }
    unset multiplot
    unset output
}
