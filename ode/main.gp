# Run from ode/: gnuplot main.gp
reset
set encoding utf8
set terminal pngcairo size 1200,800 enhanced font 'Helvetica,14'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

# =========================================================
# 課題3: 収束次数の確認 (log-log plot of error vs dt)
# =========================================================
set output 'figure/assignment3_error.png'
set title 'Assignment 3: Global Error at t = 1 vs Step Size {/Symbol D}t'
set xlabel 'Step size {/Symbol D}t = 2^{-i}'
set ylabel 'Absolute error E^{(i)} = |u_N^{(i)} - e|'
set logscale xy
set format x '10^{%T}'
set format y '10^{%T}'
set key bottom right box opaque
plot 'data/assignment3.dat' using (2**(-$1)):7 with linespoints pt 7 ps 1.2 lw 2 lc rgb '#d62728' title 'FE (1st order)', \
     'data/assignment3.dat' using (2**(-$1)):3 with linespoints pt 5 ps 1.2 lw 2 lc rgb '#ff7f0e' title 'AB2 (2nd order)', \
     'data/assignment3.dat' using (2**(-$1)):9 with linespoints pt 9 ps 1.2 lw 2 lc rgb '#2ca02c' title 'Heun (2nd order)', \
     'data/assignment3.dat' using (2**(-$1)):($5>0?$5:1/0) with linespoints pt 11 ps 1.2 lw 2 lc rgb '#1f77b4' title 'AB3 (3rd order)', \
     'data/assignment3.dat' using (2**(-$1)):11 with linespoints pt 13 ps 1.2 lw 2 lc rgb '#9467bd' title 'RK4 (4th order)'

# =========================================================
# 課題4: 安定性解析 (alpha=1, beta=1, alpha*dt = 0.5, 1.0, 2.0, 4.0)
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,900 enhanced font 'Helvetica,13'
set output 'figure/assignment4_stability.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

set multiplot layout 2,2 title 'Assignment 4: Stability Comparison ({/Symbol a} = 1.0, {/Symbol b} = 1.0, u* = 1.0)' font 'Helvetica,15'

# (a) alpha*dt = 0.5
set title '{/Symbol a}{/Symbol D}t = 0.5 (Stable for all)'
set xlabel 'Step n'
set ylabel '|u_n - u*|'
set logscale y
set format y '10^{%T}'
set yrange [1e-8:10]
set key top right
plot 'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==0.50 ? $4 : 1/0):(abs($5-1.0)>0?abs($5-1.0):1/0) with linespoints pt 7 ps 0.7 lw 1.8 lc rgb '#1f77b4' title 'CN', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==0.50 ? $4 : 1/0):(abs($6-1.0)>0?abs($6-1.0):1/0) with linespoints pt 5 ps 0.7 lw 1.8 lc rgb '#2ca02c' title 'Heun', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==0.50 ? $4 : 1/0):(abs($7-1.0)>0?abs($7-1.0):1/0) with linespoints pt 9 ps 0.7 lw 1.8 lc rgb '#d62728' title 'PC2 (AB2-AM2)'

# (b) alpha*dt = 1.0
set title '{/Symbol a}{/Symbol D}t = 1.0 (Stable for all)'
set yrange [1e-8:10]
plot 'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==1.00 ? $4 : 1/0):(abs($5-1.0)>0?abs($5-1.0):1/0) with linespoints pt 7 ps 0.7 lw 1.8 lc rgb '#1f77b4' title 'CN', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==1.00 ? $4 : 1/0):(abs($6-1.0)>0?abs($6-1.0):1/0) with linespoints pt 5 ps 0.7 lw 1.8 lc rgb '#2ca02c' title 'Heun', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==1.00 ? $4 : 1/0):(abs($7-1.0)>0?abs($7-1.0):1/0) with linespoints pt 9 ps 0.7 lw 1.8 lc rgb '#d62728' title 'PC2 (AB2-AM2)'

# (c) alpha*dt = 2.0 (stability boundary)
unset logscale y
set format y '%g'
set title '{/Symbol a}{/Symbol D}t = 2.0 (Boundary: CN exact, Heun const, PC2 linear divergence)'
set ylabel 'u_n'
set autoscale y
set key bottom left
plot 'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==2.00 ? $4 : 1/0):5 with linespoints pt 7 ps 0.7 lw 1.8 lc rgb '#1f77b4' title 'CN', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==2.00 ? $4 : 1/0):6 with linespoints pt 5 ps 0.7 lw 1.8 lc rgb '#2ca02c' title 'Heun', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==2.00 ? $4 : 1/0):7 with linespoints pt 9 ps 0.7 lw 1.8 lc rgb '#d62728' title 'PC2 (AB2-AM2)'

# (d) alpha*dt = 4.0 (unstable for Heun and PC2)
set title '{/Symbol a}{/Symbol D}t = 4.0 (CN damped oscillation; Heun and PC2 diverge)'
set ylabel '|u_n - u*|'
set logscale y
set format y '10^{%T}'
set autoscale y
set key top left
plot 'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==4.00 ? $4 : 1/0):(abs($5-1.0)>0?abs($5-1.0):1/0) with linespoints pt 7 ps 0.7 lw 1.8 lc rgb '#1f77b4' title 'CN', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==4.00 ? $4 : 1/0):(abs($6-1.0)>0?abs($6-1.0):1/0) with linespoints pt 5 ps 0.7 lw 1.8 lc rgb '#2ca02c' title 'Heun', \
     'data/assignment4.dat' using ($1==1.0 && $2==1.0 && $3==4.00 ? $4 : 1/0):(abs($7-1.0)>0?abs($7-1.0):1/0) with linespoints pt 9 ps 0.7 lw 1.8 lc rgb '#d62728' title 'PC2 (AB2-AM2)'

unset multiplot

# =========================================================
# 課題5: 陽的中点法の無条件不安定性
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,550 enhanced font 'Helvetica,13'
set output 'figure/assignment5_instability.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

set multiplot layout 1,2 title 'Assignment 5: Unconditional Instability of Explicit Midpoint Method' font 'Helvetica,15'

# Left: numerical vs exact for dt = 0.1 (t in [0, 5])
set title 'Oscillatory divergence ({/Symbol D}t = 0.1, t {/Symbol \316} [0, 5])'
set xlabel 'Time t'
set ylabel 'u(t)'
set xrange [0:5]
set yrange [-5:7]
set key top left
plot 'data/assignment5.dat' using ($1==0.1000 ? $3 : 1/0):4 with lines lw 1.8 lc rgb '#d62728' title 'Numerical ({/Symbol D}t = 0.1)', \
     'data/assignment5.dat' using ($1==0.1000 ? $3 : 1/0):5 with lines lw 2.2 dt 2 lc rgb '#000000' title 'Exact u(t) = (e^{-2t} + 1)/2'

# Right: error growth on log scale for all dt
set title 'Absolute error |u_n - u(t_n)| for various {/Symbol D}t'
set xlabel 'Time t'
set ylabel 'Absolute error'
set xrange [0:10]
set autoscale y
set logscale y
set format y '10^{%T}'
set key bottom right
plot 'data/assignment5.dat' using ($1==0.1000 && $6>0 ? $3 : 1/0):6 with lines lw 1.8 lc rgb '#d62728' title '{/Symbol D}t = 0.1', \
     'data/assignment5.dat' using ($1==0.0500 && $6>0 ? $3 : 1/0):6 with lines lw 1.8 lc rgb '#ff7f0e' title '{/Symbol D}t = 0.05', \
     'data/assignment5.dat' using ($1==0.0250 && $6>0 ? $3 : 1/0):6 with lines lw 1.8 lc rgb '#2ca02c' title '{/Symbol D}t = 0.025', \
     'data/assignment5.dat' using ($1==0.0125 && $6>0 ? $3 : 1/0):6 with lines lw 1.8 lc rgb '#1f77b4' title '{/Symbol D}t = 0.0125'

unset multiplot

# =========================================================
# 課題6: Allee効果モデル (弧長法と通常前進Euler法の比較)
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,550 enhanced font 'Helvetica,13'
set output 'figure/assignment6_allee.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

set multiplot layout 1,2 title "Assignment 6: Allee Effect Model u' = (u - 1)u" font 'Helvetica,15'

# Left: all 6 initial values via arc-length FE
set title 'Arc-length FE ({/Symbol D}s = 0.01) for various u_0'
set xlabel 'Time t'
set ylabel 'u(t)'
set xrange [0:5]
set yrange [-0.8:12]
set key top right
set arrow 1 from log(2), -0.8 to log(2), 12 nohead dt 2 lc rgb '#d62728'
set arrow 2 from log(3), -0.8 to log(3), 12 nohead dt 2 lc rgb '#ff7f0e'
plot 'data/assignment6.dat' using ($1==2.0 ? $4 : 1/0):5 with lines lw 2 lc rgb '#d62728' title 'u_0 = 2.0 (t* = ln 2)', \
     'data/assignment6.dat' using ($1==1.5 ? $4 : 1/0):5 with lines lw 2 lc rgb '#ff7f0e' title 'u_0 = 1.5 (t* = ln 3)', \
     'data/assignment6.dat' using ($1==1.0 ? $4 : 1/0):5 with lines lw 2 lc rgb '#2ca02c' title 'u_0 = 1.0', \
     'data/assignment6.dat' using ($1==0.5 ? $4 : 1/0):5 with lines lw 2 lc rgb '#1f77b4' title 'u_0 = 0.5', \
     'data/assignment6.dat' using ($1==0.0 ? $4 : 1/0):5 with lines lw 2 lc rgb '#7f7f7f' title 'u_0 = 0.0', \
     'data/assignment6.dat' using ($1==-0.5 ? $4 : 1/0):5 with lines lw 2 lc rgb '#9467bd' title 'u_0 = -0.5'

unset arrow 1
unset arrow 2

# Right: blow-up comparison (arc-length FE vs standard FE vs exact) for u0 = 1.5, 2.0
set title 'Blow-up comparison: Arc-length FE vs Standard FE'
set xlabel 'Time t'
set ylabel 'u(t)'
set xrange [0:1.3]
set yrange [0:12]
set key top left
set arrow 3 from log(2), 0 to log(2), 12 nohead dt 3 lc rgb '#555555'
set arrow 4 from log(3), 0 to log(3), 12 nohead dt 3 lc rgb '#555555'
plot 'data/assignment6.dat' using ($1==2.0 ? $4 : 1/0):5 with lines lw 2 lc rgb '#d62728' title 'Arc-length FE (u_0=2.0)', \
     'data/assignment6_fe.dat' using ($1==2.0 ? $3 : 1/0):4 with lines lw 2 dt 2 lc rgb '#d62728' title 'Standard FE (u_0=2.0)', \
     'data/assignment6.dat' using ($1==2.0 ? $4 : 1/0):6 with lines lw 1.5 dt 4 lc rgb '#000000' title 'Exact (u_0=2.0, 1.5)', \
     'data/assignment6.dat' using ($1==1.5 ? $4 : 1/0):5 with lines lw 2 lc rgb '#1f77b4' title 'Arc-length FE (u_0=1.5)', \
     'data/assignment6_fe.dat' using ($1==1.5 ? $3 : 1/0):4 with lines lw 2 dt 2 lc rgb '#1f77b4' title 'Standard FE (u_0=1.5)', \
     'data/assignment6.dat' using ($1==1.5 ? $4 : 1/0):6 with lines lw 1.5 dt 4 lc rgb '#000000' notitle

unset multiplot

# =========================================================
# 課題7-1 (a): Lorenz x(t) for t in [0, 100], eps = 0
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,500 enhanced font 'Helvetica,14'
set output 'figure/assignment7_1_xt.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set title 'Assignment 7-1: Lorenz System x(t) ({/Symbol e} = 0, RK4, {/Symbol D}t = 10^{-3})'
set xlabel 'Time t'
set ylabel 'x(t)'
set xrange [0:100]
unset key
plot 'data/assignment7_traj.dat' using 1:2 with lines lw 1.2 lc rgb '#1f77b4'

# =========================================================
# 課題7-1 (b): Lorenz 3D trajectory (x, y, z)
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1000,800 enhanced font 'Helvetica,14'
set output 'figure/assignment7_1_3d.png'
set title 'Assignment 7-1: Lorenz Attractor in x-y-z Space ({/Symbol e} = 0, t {/Symbol \316} [0, 100])'
set xlabel 'x'
set ylabel 'y'
set zlabel 'z'
set view 65, 35
set ticslevel 0
unset key
splot 'data/assignment7_traj.dat' using 2:3:4 with lines lw 0.8 lc rgb '#1f77b4'

# =========================================================
# 課題7-2: Convergence of x(t) at t = 15, 30, 60 vs i
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,900 enhanced font 'Helvetica,13'
set output 'figure/assignment7_2_dt.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

set multiplot layout 3,1 title 'Assignment 7-2: Effect of Step Size {/Symbol D}t = 0.01 {/Symbol \264} 2^{-i} on x(t)' font 'Helvetica,15'

set xlabel ''
set ylabel 'x(15)'
set title 't = 15'
set xrange [-0.5:13.5]
set xtics 0,1,13
set key bottom right
plot "< awk '$1==\"fe\" && $2==0 && $4==15 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 7 ps 1.1 lw 1.6 lc rgb '#d62728' title 'Forward Euler', \
     "< awk '$1==\"rk4\" && $2==0 && $4==15 && ($3-0.0001)*( $3-0.0001)>1e-18 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 5 ps 1.1 lw 1.6 lc rgb '#1f77b4' title 'RK4'

set title 't = 30'
set ylabel 'x(30)'
set key top right
plot "< awk '$1==\"fe\" && $2==0 && $4==30 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 7 ps 1.1 lw 1.6 lc rgb '#d62728' title 'Forward Euler', \
     "< awk '$1==\"rk4\" && $2==0 && $4==30 && ($3-0.0001)*($3-0.0001)>1e-18 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 5 ps 1.1 lw 1.6 lc rgb '#1f77b4' title 'RK4'

set title 't = 60'
set xlabel 'i ({/Symbol D}t = 0.01 {/Symbol \264} 2^{-i})'
set ylabel 'x(60)'
set key top right
plot "< awk '$1==\"fe\" && $2==0 && $4==60 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 7 ps 1.1 lw 1.6 lc rgb '#d62728' title 'Forward Euler', \
     "< awk '$1==\"rk4\" && $2==0 && $4==60 && ($3-0.0001)*($3-0.0001)>1e-18 {print -log($3/0.01)/log(2), $5}' data/assignment7.dat" using 1:2 with linespoints pt 5 ps 1.1 lw 1.6 lc rgb '#1f77b4' title 'RK4'

unset multiplot

# =========================================================
# 課題7-3: Sensitivity to initial perturbation eps
# =========================================================
reset
set encoding utf8
set terminal pngcairo size 1200,550 enhanced font 'Helvetica,13'
set output 'figure/assignment7_3_eps.png'
set grid back lc rgb '#dddddd'
set tics out
set border 3
set xtics nomirror
set ytics nomirror

set title 'Assignment 7-3: Sensitivity to Initial Perturbation {/Symbol e} (RK4, {/Symbol D}t = 10^{-4})'
set xlabel 'Time t'
set ylabel 'x(t)'
set xrange [0:40]
set key top left horizontal
plot 'data/assignment7_eps.dat' using ($1==0.0 ? $2 : 1/0):3 with lines lw 2.0 lc rgb '#000000' title '{/Symbol e} = 0', \
     'data/assignment7_eps.dat' using ($1==0.1 ? $2 : 1/0):3 with lines lw 1.5 lc rgb '#d62728' title '{/Symbol e} = 0.1', \
     'data/assignment7_eps.dat' using ($1==0.01 ? $2 : 1/0):3 with lines lw 1.5 lc rgb '#2ca02c' title '{/Symbol e} = 0.01', \
     'data/assignment7_eps.dat' using ($1==0.001 ? $2 : 1/0):3 with lines lw 1.5 lc rgb '#1f77b4' title '{/Symbol e} = 0.001'
