# Assignment 5: yearly mean total sunspot number (column 1: year, column 2: relative number).
reset
set encoding utf8
set terminal pngcairo size 1800,700 enhanced font 'Helvetica,22'
set output 'figure/assignment5_sunspots.png'
set xlabel 'Year'
set ylabel 'Sunspot relative number (annual mean)'
set xrange [1700:2021]
set yrange [0:*]
set xtics 25
set ytics 50
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set grid back lc rgb '#dddddd'
unset key
plot 'materials/3.高速フーリエ変換/問題５ _太陽表面の黒点に関するデータの解析__/SN_y_tot_V2.0.txt' using 1:2 with lines lw 2 lc rgb '#0072B2'
unset output

# Monthly samples: sampling frequency = 12/year, so nu_k = 12k/N.
N5 = 2048
set terminal pngcairo size 2000,850 enhanced font 'Helvetica,22'
set output 'figure/assignment5_periodogram.png'
set multiplot layout 1,2 margins 0.07,0.98,0.13,0.88 spacing 0.09,0.0
set xlabel 'Frequency ν (year^{-1})'
set ylabel 'S_k'
set key top right font ',17'
set style line 51 lc rgb '#0072B2' lw 2
set style line 52 lc rgb '#D55E00' lw 2
set title 'Monthly sunspots: N = 2048'
set xrange [0:6]
set xtics 1
set logscale y
set yrange [*:*]
set ytics autofreq
plot 'data/assignment5.dat' index 0 using ($1*12.0/N5):2 with lines ls 51 title 'Rectangular', \
     'data/assignment5.dat' index 1 using ($1*12.0/N5):2 with lines ls 52 title 'Parzen'
unset logscale y
set title 'Low-frequency detail'
set xrange [0.03:0.3]
set xtics 0.05
set yrange [0:*]
set ytics autofreq
plot 'data/assignment5.dat' index 0 using ($1*12.0/N5):2 with linespoints ls 51 pt 7 ps 0.5 title 'Rectangular', \
     'data/assignment5.dat' index 1 using ($1*12.0/N5):2 with linespoints ls 52 pt 7 ps 0.5 title 'Parzen'
unset multiplot
unset output
