quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_fir31_lp_sym/i_clk
add wave -noupdate /tb_fir31_lp_sym/i_rst_n
add wave -noupdate /tb_fir31_lp_sym/i_valid
add wave -noupdate /tb_fir31_lp_sym/i_data
add wave -noupdate /tb_fir31_lp_sym/o_valid
add wave -noupdate /tb_fir31_lp_sym/o_data
add wave -noupdate /tb_fir31_lp_sym/dut/acc_reg
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 260
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
update
