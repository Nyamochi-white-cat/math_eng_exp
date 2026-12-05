# fft/ から gnuplot plots/report_assignment4.gp で保存済みデータを作図する。
reset
set encoding utf8
set terminal pngcairo size 2400,1500 enhanced font 'Helvetica,28'
set grid back lc rgb '#dddddd'
set border 3
set tics out
set xtics nomirror
set ytics nomirror
unset key
array Ns[7] = [256,512,1024,2048,4096,8192,16384]
array deltas[3] = [0.2,0.1,0.05]
array windows[3] = ['Rectangular','Parzen','Hann']
array files[3] = ['rectangular','parzen','hann']
array colors[3] = ['#0072B2','#D55E00','#009E73']
case_index(d,j,w) = 21*d+3*j+w
# j は N_values の0始まりの添字。上段は直前の試行、下段は採用した Nc。
do for [w=0:2] {
 set output sprintf('figure/report_assignment4_%s.png',files[w+1])
 set multiplot layout 2,3 rowsfirst margins 0.075,0.985,0.085,0.91 spacing 0.105,0.16 title sprintf('%s window; sampling frequency = 50', windows[w+1]) font ',34'
 do for [r=0:1] {
  do for [d=0:2] {
   jc = (w==0 && d==1 ? 2 : d + (w==2 ? 1 : 0))
   j = (r==0 ? (jc>0 ? jc-1 : 0) : jc)
   N=Ns[j+1]; delta=deltas[d+1]
   halfwidth=(3*delta>0.4 ? 3*delta : 0.4)
   set xrange [10-halfwidth:10+halfwidth]
   set yrange [0:0.8]
   set xtics 0.2
   set ytics 0.2
   set xlabel 'Frequency ν_k = 50k/N'
   set ylabel 'S_k'
   set label 1 sprintf('δ = %g, N = %d',delta,N) at graph 0.5,1.1 center
   set arrow 1 from first 10-delta,graph 0 to first 10-delta,graph 1 nohead back dt 2 lw 2 lc rgb '#777777'
   set arrow 2 from first 10+delta,graph 0 to first 10+delta,graph 1 nohead back dt 2 lw 2 lc rgb '#777777'
   plot 'data/assignment4.dat' index (case_index(d,j,w)+1) every ::0::(N/2) using ($1*50/N):2 with linespoints lc rgb colors[w+1] lw 3 pt 7 ps 0.6
   unset label 1
  }
 }
 unset multiplot
 unset output
}
