transcript on
onerror {resume}

set ROOT [file normalize [file join [pwd]]]

puts "ROOT = $ROOT"

if {[file exists sim/work/rms]} {
    file delete -force sim/work/rms
}
vlib sim/work/rms
vmap work sim/work/rms

vlog -sv $ROOT/rtl/rms/rms_window_ctrl.v
vlog -sv $ROOT/rtl/rms/square_accum.v
vlog -sv $ROOT/rtl/rms/sqrt_uint.v
vlog -sv $ROOT/rtl/rms/rms_core.v
vlog -sv $ROOT/sim/tb/tb_rms_core.sv

vsim -voptargs=+acc work.tb_rms_core

if {[file exists sim/do/rms_wave.do]} {
    do sim/do/rms_wave.do
}

run 1 ms
