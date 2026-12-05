# Assignment 3: requires data/assignment3.dat (make run-assignment3).
reset
set encoding utf8
set terminal pngcairo size 2000,1800 enhanced font 'Helvetica,22'
set output 'figure/assignment3.png'
set grid back lc rgb '#dddddd'
set border 3
set tics out
set xtics nomirror
set ytics nomirror
unset key
set style line 1 lc rgb '#0072B2' lw 2
set style line 2 lc rgb '#D55E00' lw 2 pt 7 ps 0.5
N = 256
f = 10.0
conditions = 'f/10 f/sqrt(14) f/sqrt(10)'
set multiplot layout 3,2 rowsfirst title 'Assignment 3: sampled signals and one-sided periodograms (N = 256, f = 10)' font ',26'
do for [i=0:2] {
    unset logscale y
    set format y '%g'
    set xrange [0:N/f]
    set yrange [-1:1]
    set xtics 5
    set ytics 0.5
    set xlabel 'Time t = n/f'
    set ylabel 'x(t)'
    set title sprintf('f_s = %s: sampled signal', word(conditions, i+1))
    plot 'data/assignment3.dat' index (2*i) using ($1/f):2 with lines ls 1

    set xrange [0:f/2]
    set yrange [0:0.14]
    set xtics 1
    set ytics 0.025
    set xlabel 'Frequency ν_k = k f/N'
    set ylabel 'S_k'
    set title sprintf('f_s = %s: periodogram', word(conditions, i+1))
    plot 'data/assignment3.dat' index (2*i+1) using ($1*f/N):2 with linespoints ls 2
}
unset multiplot
unset output

# Compare the theoretical one-sided PSD with the sampled periodogram.
# The height of each spectral line is its average power A^2/2.
reset
set encoding utf8
set terminal pngcairo size 2200,1800 enhanced font 'Helvetica,22'
set output 'figure/assignment3_theory.png'
set grid back lc rgb '#dddddd'
set border 3
set tics out
set xtics nomirror
set ytics nomirror
unset key
array scales[3] = [1.0, 10/sqrt(14), 10/sqrt(10)]
array labels[3] = ['f/10', 'f/√14', 'f/√10']
$spectral_lines << EOD
0.5 0.125
1 0.03125
1.7320508075688772 0.013888888888888888
EOD
set multiplot layout 3,2 rowsfirst title 'Assignment 3: theoretical spectrum vs. sampled periodogram (N = 256, f = 10)' font ',27'
do for [i=1:3] {
    s = scales[i]
    set title sprintf('Theoretical spectral lines: f_s = %s', labels[i])
    set xrange [0:6]
    set yrange [0:0.14]
    set xtics 1
    set ytics 0.025
    set xlabel 'Frequency ν (cycles per unit time)'
    set ylabel 'Power'
    set arrow 1 from first f/2, graph 0 to first f/2, graph 1 nohead dt 2 lw 2 lc rgb '#666666'
    set label 2 'f/2 = 5' at first f/2, graph 0.7 right offset -1,0 font ',18' tc rgb '#666666'
    plot $spectral_lines using ($1*s):2 with impulses lc rgb '#0072B2' lw 3, \
         $spectral_lines using ($1*s):2 with points lc rgb '#0072B2' pt 9 ps 1.2

    set title sprintf('Periodogram S_k: f_s = %s', labels[i])
    set ylabel 'S_k'
    plot 'data/assignment3.dat' index (2*i-1) using ($1*f/N):2 \
         with linespoints lc rgb '#D55E00' lw 2 pt 7 ps 0.5

    unset label 2
    unset arrow 1
}
unset multiplot
unset output
