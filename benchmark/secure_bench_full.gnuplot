# Execute the below command after output
# gnuplot -c secure_bench_full.gnuplot
# cat secure_bench_full.svg | sed 's/450/200/' | sed '/gnuplot_canvas/{s/>$/ transform="translate(325, -20) scale(0.75) rotate(90)">/}' | sponge secure_bench_full.svg
set title ''
set ylabel 'Total Runtime(sec)' offset 4,0
set xlabel ''
set grid
set term svg dynamic size 300,450
set output 'secure_bench_full.svg'
set boxwidth 0.75
set xtics rotate by 90 scale 0
set xtics center offset 0,-3
set ytics rotate by 90
set style fill solid
set nokey
set style data histograms
set boxwidth 0.75 # between boxes
set tmargin 2
set bmargin 7
set yrange [0:11]
set linetype 1 linecolor rgb "#48EBFF"
set linetype 2 linecolor rgb "#48EBFF"
set linetype 3 linecolor rgb "#FF6489"
set linetype 4 linecolor rgb "#FF6489"
set linetype 5 linecolor rgb "#FF6489"
set linetype 6 linecolor rgb "#FF6489"

set datafile separator ','
plot 'secure_bench_full.csv' using 1:3:($1):xtic(2) with boxes linecolor variable,'' using :3:3 with labels center offset 3.5,1.7 tc rgb "black" rotate by 90
