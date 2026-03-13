transcript on
onerror {resume}

set ROOT [file normalize [file join [pwd]]]

puts "ROOT = $ROOT"

if {[file exists sim/work/top]} {
    file delete -force sim/work/top
}
vlib sim/work/top
vmap work sim/work/top

vlog -sv $ROOT/rtl/common/round_sat.v
vlog -sv $ROOT/rtl/common/valid_pipe.v
vlog -sv $ROOT/rtl/common/delay_line.v

vlog -sv $ROOT/rtl/fir/fir31_coeff_rom.v
vlog -sv $ROOT/rtl/fir/fir31_lp_sym.v

vlog -sv $ROOT/rtl/cic/cic_integrator.v
vlog -sv $ROOT/rtl/cic/cic_comb.v
vlog -sv $ROOT/rtl/cic/cic_decimator_n4_r10.v

vlog -sv rtl/rms/rms_window_ctrl.v
vlog -sv $ROOT/rtl/rms/square_accum.v
vlog -sv $ROOT/rtl/rms/sqrt_uint.v
vlog -sv $ROOT/rtl/rms/rms_core.v

vlog -sv $ROOT/rtl/top/fir_cic_rms_top.v
vlog -sv $ROOT/sim/tb/tb_fir_cic_rms_top.sv

vsim -voptargs=+acc work.tb_fir_cic_rms_top

if {[file exists sim/do/top_wave.do]} {
    do $ROOT/sim/do/top_wave.do
}

run 80 ms
