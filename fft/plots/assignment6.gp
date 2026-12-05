# Assignment 6(a): all 392 SPECMAP samples; skip metadata and column headings.
reset
set encoding utf8
set terminal pngcairo size 1800,750 enhanced font 'Helvetica,24'
set output 'figure/assignment6_isotopes.png'
set xlabel 'Age [ka BP]'
set ylabel 'δ^{18}O [‰]'
set xrange [0:800]
set yrange [-2.5:2.5]
set xtics 100
set ytics 1
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set grid back lc rgb '#dddddd'
unset key
plot 'materials/3.高速フーリエ変換/問題６ _氷期―間氷期サイクルの解析_/SPECMAPStack.tab' skip 10 using 1:2 with lines lw 2 lc rgb '#0072B2'
unset output

# Assignment 6(b): sampling interval = 2 ka, so nu_k = k/(2N).
N6 = 256
set terminal pngcairo size 2000,850 enhanced font 'Helvetica,22'
set output 'figure/assignment6_periodogram.png'
set multiplot layout 1,2 margins 0.07,0.98,0.13,0.88 spacing 0.09,0.0
set xlabel 'Frequency ν (ka^{-1})'
set ylabel 'S_k'
set key top right font ',17'
set style line 61 lc rgb '#0072B2' lw 2
set style line 62 lc rgb '#D55E00' lw 2
set title 'SPECMAP: N = 256, sampling interval = 2 ka'
set xrange [0:0.25]
set xtics 0.05
set logscale y
set format y '10^{%L}'
set yrange [*:*]
set ytics autofreq
plot 'data/assignment6_start0.dat' index 0 using ($1/(2.0*N6)):2 with lines ls 61 title 'Rectangular', \
     'data/assignment6_start0.dat' index 1 using ($1/(2.0*N6)):2 with lines ls 62 title 'Parzen'
unset logscale y
set title 'Low-frequency detail'
set xrange [0:0.06]
set format y '%g'
set xtics 0.01
set yrange [0:*]
set ytics autofreq
plot 'data/assignment6_start0.dat' index 0 using ($1/(2.0*N6)):2 with linespoints ls 61 pt 7 ps 0.5 title 'Rectangular', \
     'data/assignment6_start0.dat' index 1 using ($1/(2.0*N6)):2 with linespoints ls 62 pt 7 ps 0.5 title 'Parzen'
unset multiplot
unset output

# Assignment 6: compare the saved segments; no experiment rerun.
reset
set encoding utf8
N6 = 256
starts6 = '0 34 68 102 136'
set terminal pngcairo size 2200,1800 enhanced font 'Helvetica,23'
set output 'figure/assignment6_start_comparison.png'
set multiplot layout 3,2 rowsfirst margins 0.08,0.98,0.06,0.93 spacing 0.10,0.12 title 'SPECMAP: changing segment start (N = 256, sampling interval = 2 ka)' font ',27'
set xlabel 'Frequency ν (ka^{-1})'
set ylabel 'S_k'
set xrange [0:0.06]
set yrange [0:0.45]
set xtics 0.01
set ytics 0.1
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set grid back lc rgb '#dddddd'
set key top right font ',17'
set style line 61 lc rgb '#0072B2' lw 2 pt 7 ps 0.5
set style line 62 lc rgb '#D55E00' lw 2 pt 7 ps 0.5
system 'python3 assignment6_peaks.py'
do for [j6=1:words(starts6)] {
    start6 = int(word(starts6,j6))
    file6 = sprintf('data/assignment6_start%d.dat',start6)
    set title sprintf('Start index %d: %d–%d ka BP',start6,2*start6,2*(start6+N6-1))
    plot file6 index 0 using ($1/(2.0*N6)):2 with linespoints ls 61 title 'Rectangular', \
         file6 index 1 using ($1/(2.0*N6)):2 with linespoints ls 62 title 'Parzen'
}
unset multiplot
unset output

set terminal pngcairo size 2000,850 enhanced font 'Helvetica,23'
set output 'figure/assignment6_peak_periods.png'
set multiplot layout 1,2 margins 0.07,0.98,0.13,0.84 spacing 0.10,0.0 title 'Peak selection: k ≥ 4 (k = 0–3 excluded)' font ',24'
set xlabel 'Segment start age [ka BP]'
set ylabel 'Estimated period [ka]'
set xrange [-10:280]
set logscale y
set yrange [15:140]
set ytics ('20' 20, '40' 40, '60' 60, '100' 100)
set xtics 0,68,272
set key top left font ',17'
set style line 71 lc rgb '#0072B2' lw 2 pt 6 ps 1.3
set style line 72 lc rgb '#D55E00' lw 2 pt 8 ps 1.3 dt 2
set style line 73 lc rgb '#009E73' lw 2 pt 4 ps 1.3 dt 3
window_names6 = 'Rectangular Parzen'
do for [w6=0:1] {
    set title sprintf('%s: three strongest local peaks',word(window_names6,w6+1))
    plot for [rank6=1:3] 'data/assignment6_peak_periods.dat' \
        using ($3==w6 && $4==rank6 ? $2 : 1/0):7 \
        smooth unique with linespoints ls (70+rank6) title sprintf('Rank %d',rank6)
}
unset multiplot
unset logscale y
unset output
