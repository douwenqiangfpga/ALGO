transcript on
onerror {resume}

set ROOT [file normalize [file join [pwd]]]

puts "ROOT = $ROOT"

if {[file exists sim/work/fir]} {
    file delete -force sim/work/fir
}
vlib sim/work/fir
vmap work sim/work/fir

vlog -sv [file join $ROOT rtl common round_sat.v]
vlog -sv [file join $ROOT rtl common valid_pipe.v]
vlog -sv [file join $ROOT rtl common delay_line.v]
vlog -sv [file join $ROOT rtl fir fir31_coeff_rom.v]
vlog -sv [file join $ROOT rtl fir fir31_lp_sym.v]
vlog -sv [file join $ROOT sim tb tb_fir31_lp_sym.sv]

vsim -voptargs=+acc work.tb_fir31_lp_sym

set WAVE_DO [file join $ROOT sim do fir_wave.do]
if {[file exists $WAVE_DO]} {
    do $WAVE_DO
}

run 200 us
