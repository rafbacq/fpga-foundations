# Create output directories
file mkdir build
file mkdir reports

# Read SystemVerilog source files
read_verilog -sv [list rtl/counter.sv rtl/debounce.sv boards/pynq_z2/top.sv]

# Read physical and timing constraints
read_xdc constraints/top.xdc

# Synthesis
synth_design -top top -part xc7z020clg400-1

# Implementation
opt_design
place_design
phys_opt_design
route_design

# Generate reports
report_timing_summary -file reports/top_timing.rpt
report_utilization -file reports/top_util.rpt
report_methodology -file reports/methodology.rpt

# Generate FPGA bitstream
write_bitstream -force build/top.bit