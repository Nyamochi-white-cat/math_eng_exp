# Run from opt/: gnuplot main.gp
reset
set encoding utf8
set terminal pngcairo size 1200,800
set output 'figure/assignment1.png'
set title 'f(x) = x^3 + 2x^2 - 5x - 6'
set xlabel 'x'
set ylabel 'f(x)'
set xrange [-10:10]
set yrange [-10:10]
set xtics 1
set ytics 1
set grid xtics ytics back
set zeroaxis
set tics out
set border 3
set xtics nomirror
set ytics nomirror
set samples 1000

plot x**3 + 2*x**2 - 5*x - 6 with lines lw 2 title 'f(x)'

unset output
