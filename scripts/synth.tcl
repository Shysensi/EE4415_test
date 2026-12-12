# Yosys synthesis to an open standard-cell library (SKY130 or ASAP7).
# Run through the top-level Makefile: `make synth` or `make synth PDK=asap7`.
yosys -import

set top   $::env(TOP)
set clkps $::env(CLOCK_PS)
set libs  [glob $::env(LIB_DIR)/*.lib.gz]

# Build "-liberty a -liberty b ..." for commands that take several libraries.
set libargs {}
foreach l $libs { lappend libargs -liberty $l }

# Standard cells as black boxes, so port directions are known.
foreach l $libs { read_liberty -lib $l }

foreach f [split [string trim $::env(RTL)]] {
    read_verilog -sv $f
}

synth -top $top -flatten
dfflibmap {*}$libargs
abc {*}$libargs -D $clkps -script "+strash;dch -f;map -D $clkps;topo;buffer -p;upsize -D $clkps;dnsize -D $clkps;stime -p"
opt_clean
check -assert

tee -o build/area.rpt stat {*}$libargs
write_verilog -noattr build/${top}_netlist.v
