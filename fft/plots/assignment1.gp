# Run from fft/: gnuplot plots/assignment1.gp
reset
set encoding utf8
set terminal pngcairo size 2400,1800 enhanced font 'Helvetica,18'
set samples 12001
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set xlabel 't'
set ylabel 'x(t), S_M(t)'
set key outside top center horizontal font ',14' samplen 2
set style line 1 lc rgb '#333333' lw 2 dt 2
set style line 2 lc rgb '#0072B2' lw 2

# M は最高調波の次数（定数項は a_0/2）。候補を変更する場合はここを編集する。
M_values = '1 2 3 5 10 20 50 100 200'
A(t) = t - floor(t)
B(t) = abs(cos(pi*t/2))
S_A(t, M) = 0.5 - sum [k=1:M] sin(2*pi*k*t)/(pi*k)
S_B(t, M) = 2/pi + sum [k=1:M] 4*(-1)**(k+1)*cos(pi*k*t)/(pi*(4*k*k-1))

# A: 不連続点 t=0,1 の前後とオーバーシュートが見える範囲。
set xrange [-0.2:1.2]
set yrange [-0.15:1.15]
set xtics 0.2
set ytics 0.25
set output 'figure/assignment1_A_candidates.png'
set multiplot layout 3,3 rowsfirst title 'A: Fourier partial sums (dashed: original, blue: partial sum)' font ',24'
do for [i=1:words(M_values)] {
    M = int(word(M_values, i))
    set title sprintf('M = %d', M)
    plot A(x) with lines ls 1 title 'Original', \
         S_A(x, M) with lines ls 2 title 'Partial sum'
}
unset multiplot
unset output

# B: 一周期 [-1,1] と、尖点 t=-1,1 の両側が見える範囲。
set xrange [-1.2:1.2]
set yrange [-0.08:1.12]
set xtics 0.5
set output 'figure/assignment1_B_candidates.png'
set multiplot layout 3,3 rowsfirst title 'B: Fourier partial sums (dashed: original, blue: partial sum)' font ',24'
do for [i=1:words(M_values)] {
    M = int(word(M_values, i))
    set title sprintf('M = %d', M)
    plot B(x) with lines ls 1 title 'Original', \
         S_B(x, M) with lines ls 2 title 'Partial sum'
}
unset multiplot
unset output

# 採用した3種類を横に並べた図（候補比較と同じ軸範囲）。
set terminal pngcairo size 2400,800 enhanced font 'Helvetica,30'
set key font ',22'
set xrange [-0.2:1.2]
set yrange [-0.15:1.15]
set xtics 0.2
set output 'figure/assignment1_A.png'
set multiplot layout 1,3 rowsfirst
do for [M in '5 10 50'] {
    set title sprintf('M = %s', M)
    plot A(x) with lines ls 1 title 'Original', \
         S_A(x, int(M)) with lines ls 2 title 'Partial sum'
}
unset multiplot
unset output

set xrange [-1.2:1.2]
set yrange [-0.08:1.12]
set xtics 0.5
set output 'figure/assignment1_B.png'
set multiplot layout 1,3 rowsfirst
do for [M in '2 5 20'] {
    set title sprintf('M = %s', M)
    plot B(x) with lines ls 1 title 'Original', \
         S_B(x, int(M)) with lines ls 2 title 'Partial sum'
}
unset multiplot
unset output

# (c): 同じ4種類の部分和を、各関数につき同じ座標軸に重ねる。
set terminal pngcairo size 1800,1100 enhanced font 'Helvetica,25'
set key outside top center horizontal maxrows 2 font ',23' samplen 3
set style line 11 lc rgb '#0072B2' lw 2.5
set style line 12 lc rgb '#D55E00' lw 2.5
set style line 13 lc rgb '#009E73' lw 2.5
set style line 14 lc rgb '#CC79A7' lw 2.5
set style line 15 lc rgb '#E69F00' lw 2.5
set style line 16 lc rgb '#6A51A3' lw 2.5
convergence_M_values = '1 5 20 50'

set xrange [-0.2:1.2]
set yrange [-0.15:1.15]
set xtics 0.2
set title 'A: Fourier partial sums'
set output 'figure/assignment1_A_convergence.png'
# 不連続点をまたぐ線分を描かないよう、元の関数を3区間に分ける。
plot for [i=1:words(convergence_M_values)] \
         S_A(x, int(word(convergence_M_values, i))) with lines ls (10+i) \
         title sprintf('M = %s', word(convergence_M_values, i)), \
     (x < 0 ? A(x) : 1/0) with lines ls 1 lw 3 title 'Original', \
     (x >= 0 && x < 1 ? A(x) : 1/0) with lines ls 1 lw 3 notitle, \
     (x >= 1 ? A(x) : 1/0) with lines ls 1 lw 3 notitle
unset output

set xrange [-1.2:1.2]
set yrange [-0.08:1.12]
set xtics 0.5
set title 'B: Fourier partial sums'
set output 'figure/assignment1_B_convergence.png'
plot for [i=1:words(convergence_M_values)] \
         S_B(x, int(word(convergence_M_values, i))) with lines ls (10+i) \
         title sprintf('M = %s', word(convergence_M_values, i)), \
     B(x) with lines ls 1 lw 3 title 'Original'
unset output
