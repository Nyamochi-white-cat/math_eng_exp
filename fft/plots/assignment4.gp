# Assignment 4: continuous signal for the three frequency separations.
reset
set encoding utf8
set terminal pngcairo size 2400,1800 enhanced font 'Helvetica,24'
set output 'figure/assignment4.png'
set samples 40001
set grid back lc rgb '#dddddd'
set border 3
set tics out
set xtics nomirror
set ytics nomirror
unset key
set xrange [0:20]
set yrange [-2.2:2.2]
set xtics 2.5
set ytics 1
set xlabel 'Time t'
set ylabel 'x(t)'
f4 = 10.0
delta_values = '0.2 0.1 0.05'
x4(t, delta) = sin(2*pi*(f4-delta)*t) + sin(2*pi*(f4+delta)*t)
set multiplot layout 3,1 rowsfirst title 'Assignment 4: x(t) = sin[2π(f-δ)t] + sin[2π(f+δ)t], f = 10' font ',28'
do for [i=1:words(delta_values)] {
    delta = real(word(delta_values, i))
    set title sprintf('δ = %s', word(delta_values, i))
    plot x4(x, delta) with lines lc rgb '#0072B2' lw 1.5
}
unset multiplot
unset output

# Assignment 4: saved samples and periodograms, without rerunning the experiment.
# The current file separates samples from power with two blank lines, but has
# no blank lines between a power block and the next condition's samples.
reset
set encoding utf8
set terminal pngcairo size 2600,2000 enhanced font 'Helvetica,22'
set grid back lc rgb '#dddddd'
set border 3
set tics out
set xtics nomirror
set ytics nomirror
unset key
f4_sample = 50.0
N_values4 = '256 512 1024 2048 4096 8192 16384'
delta_values4 = '0.2 0.1 0.05'
window_names4 = 'Rectangular Parzen Hann'
case_index4(d,j,w) = 3*words(N_values4)*d+3*j+w
sample_start4(c) = (c == 0 ? 0 : int(word(N_values4, int((c-1)/3)%words(N_values4)+1))/2+1)
set style line 41 lc rgb '#0072B2' lw 1.3
set style line 42 lc rgb '#D55E00' lw 1.8 dt 2
set style line 43 lc rgb '#009E73' lw 1.8 dt 3
set key top right font ',14' samplen 1.5
set format y '%g'
set output 'figure/assignment4_samples.png'
set multiplot layout 3,3 rowsfirst margins 0.08,0.985,0.07,0.91 spacing 0.10,0.14 title 'Assignment 4: windowed samples (f = 10, sampling frequency = 50)' font ',26'
do for [d4=0:2] {
    do for [j4=0:2] {
        N4 = int(word(N_values4, j4+1))
        unset title
        set label 4 sprintf('δ = %s, N = %d', word(delta_values4, d4+1), N4) at graph 0.5,1.10 center front
        set xrange [0:(N4-1)/f4_sample]
        set yrange [-2.2:2.2]
        set ytics 1
        set xlabel 'Time t = n/50'
        set ylabel 'Saved sample x_n'
        plot for [w4=0:2] 'data/assignment4.dat' index (case_index4(d4,j4,w4)) \
             every ::(sample_start4(case_index4(d4,j4,w4)))::(sample_start4(case_index4(d4,j4,w4))+N4-1) \
             using ($1/f4_sample):2 with lines ls (41+w4) title word(window_names4,w4+1)
        unset label 4
    }
}
unset multiplot
unset output

set terminal pngcairo size 2600,4200 enhanced font 'Helvetica,22'
unset key
set style line 41 lc rgb '#0072B2' lw 2.5 dt 1 pt 7 ps 0.35
set style line 42 lc rgb '#D55E00' lw 2.5 dt 1 pt 7 ps 0.35
set style line 43 lc rgb '#009E73' lw 2.5 dt 1 pt 7 ps 0.35
periodogram_files4 = 'assignment4_periodogram.png assignment4_periodogram_parzen.png assignment4_periodogram_hann.png'
do for [w4=0:2] {
    set output sprintf('figure/%s',word(periodogram_files4,w4+1))
    set multiplot layout words(N_values4),3 rowsfirst margins 0.08,0.985,0.035,0.955 spacing 0.10,0.045 \
        title sprintf('Assignment 4: %s window (sampling frequency = 50; dashed: 10 ± δ)', word(window_names4,w4+1)) font ',29'
    do for [j4=0:words(N_values4)-1] {
        do for [d4=0:2] {
            N4 = int(word(N_values4, j4+1))
            delta4 = real(word(delta_values4,d4+1))
            halfwidth4 = (3*delta4 > 0.4 ? 3*delta4 : 0.4)
            unset title
            set label 4 sprintf('N = %d, δ = %s',N4,word(delta_values4,d4+1)) at graph 0.5,1.10 center front
            set xrange [10-halfwidth4:10+halfwidth4]
            set yrange [0:0.8]
            set xtics 0.2
            set ytics 0.2
            set xlabel 'Frequency ν_k = 50k/N'
            set ylabel 'S_k'
            set arrow 41 from first 10-delta4,graph 0 to first 10-delta4,graph 1 nohead back dt 2 lw 1.5 lc rgb '#888888'
            set arrow 42 from first 10+delta4,graph 0 to first 10+delta4,graph 1 nohead back dt 2 lw 1.5 lc rgb '#888888'
            plot 'data/assignment4.dat' index (case_index4(d4,j4,w4)+1) every ::0::(N4/2) \
                 using ($1*f4_sample/N4):2 with linespoints ls (41+w4)
            unset label 4
            unset arrow 41
            unset arrow 42
        }
    }
    unset multiplot
    unset output
}
