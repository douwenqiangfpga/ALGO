quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_rms_core/i_clk
add wave -noupdate /tb_rms_core/i_rst_n
add wave -noupdate /tb_rms_core/i_valid
add wave -noupdate /tb_rms_core/i_win_sel
add wave -noupdate /tb_rms_core/i_data
add wave -noupdate /tb_rms_core/o_win_done
add wave -noupdate /tb_rms_core/o_valid
add wave -noupdate /tb_rms_core/o_data
add wave -noupdate /tb_rms_core/dut/mean_reg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
configure wave -namecolwidth 240
configure wave -valuecolwidth 120
update
