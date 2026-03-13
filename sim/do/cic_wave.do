quietly WaveActivateNextPane {} 0
add wave -noupdate /tb_cic_decimator_n4_r10/i_clk
add wave -noupdate /tb_cic_decimator_n4_r10/i_rst_n
add wave -noupdate /tb_cic_decimator_n4_r10/i_valid
add wave -noupdate /tb_cic_decimator_n4_r10/i_data
add wave -noupdate /tb_cic_decimator_n4_r10/o_valid
add wave -noupdate /tb_cic_decimator_n4_r10/o_data
add wave -noupdate /tb_cic_decimator_n4_r10/in_valid_cnt
add wave -noupdate /tb_cic_decimator_n4_r10/out_valid_cnt
add wave -noupdate /tb_cic_decimator_n4_r10/dut/dec_cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 240
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
update
