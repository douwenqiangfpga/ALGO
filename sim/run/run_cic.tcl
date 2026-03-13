transcript on
onerror {resume}

# -------------------------------------------------
# enter project root (this script is in sim/run)
# -------------------------------------------------
set ROOT [file normalize [file join [pwd]]]

puts "ROOT = $ROOT"

# -------------------------------------------------
# rebuild work library
# -------------------------------------------------
if {[file exists sim/work/cic]} {
    file delete -force sim/work/cic
}
vlib sim/work/cic
vmap work sim/work/cic

# -------------------------------------------------
# compile rtl + tb
# -------------------------------------------------
vlog -sv $ROOT/rtl/common/round_sat.v
vlog -sv $ROOT/rtl/common/valid_pipe.v
vlog -sv $ROOT/rtl/common/delay_line.v

vlog -sv $ROOT/rtl/cic/cic_integrator.v
vlog -sv $ROOT/rtl/cic/cic_comb.v
vlog -sv $ROOT/rtl/cic/cic_decimator_n4_r10.v

vlog -sv $ROOT/sim/tb/tb_cic_decimator_n4_r10.sv

# -------------------------------------------------
# simulate
# -------------------------------------------------
vsim -voptargs=+acc work.tb_cic_decimator_n4_r10

# -------------------------------------------------
# load wave if exists
# -------------------------------------------------
if {[file exists sim/do/cic_wave.do]} {
    do sim/do/cic_wave.do
}

run 500 us
