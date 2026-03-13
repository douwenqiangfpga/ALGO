quietly WaveActivateNextPane {} 0

add wave -noupdate /tb_fir_cic_rms_top/i_clk
add wave -noupdate /tb_fir_cic_rms_top/i_rst_n
add wave -noupdate /tb_fir_cic_rms_top/i_adc_valid
add wave -noupdate /tb_fir_cic_rms_top/i_adc_data
add wave -noupdate /tb_fir_cic_rms_top/i_rms_win_sel

add wave -divider {TOP OUTPUT}
add wave -noupdate /tb_fir_cic_rms_top/o_fir_valid
add wave -noupdate /tb_fir_cic_rms_top/o_fir_data
add wave -noupdate /tb_fir_cic_rms_top/o_cic_valid
add wave -noupdate /tb_fir_cic_rms_top/o_cic_data
add wave -noupdate /tb_fir_cic_rms_top/o_rms_valid
add wave -noupdate /tb_fir_cic_rms_top/o_rms_data
add wave -noupdate /tb_fir_cic_rms_top/o_rms_win_done

add wave -divider {FIR OUT}
add wave -noupdate /tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/i_valid
add wave -noupdate /tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/i_data
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/sample_reg[0]  }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/sample_reg[1]  }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/sample_reg[30] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/sample_reg[31] }

add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/pair_sum[0] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/pair_sum[1] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/pair_sum[14]}
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/pair_sum[15]}

add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/coef[0] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/coef[1] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/coef[14]}
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/coef[15]}

add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/prod[0] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/prod[1] }
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/prod[14]}
add wave -noupdate {/tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/prod[15]}

add wave -noupdate /tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/acc_next
add wave -noupdate /tb_fir_cic_rms_top/u_top/u_fir31_lp_sym/acc_reg

add wave -noupdate /tb_fir_cic_rms_top/u_fir31_lp_sym/o_rms_win_done

add wave -divider {CIC DEBUG}
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_cic_decim_cnt
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_cic_decim_valid
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_cic_decim_data

add wave -divider {RMS DEBUG}
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_sample_idx
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_win_len
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_sum_valid
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_sum
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_mean_valid
add wave -noupdate /tb_fir_cic_rms_top/o_dbg_rms_mean

add wave -divider {TB COUNTER}
add wave -noupdate /tb_fir_cic_rms_top/adc_event_cnt
add wave -noupdate /tb_fir_cic_rms_top/phase_idx
add wave -noupdate /tb_fir_cic_rms_top/cic_event_cnt
add wave -noupdate /tb_fir_cic_rms_top/rms_event_cnt

TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 260
configure wave -valuecolwidth 120
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -timelineunits ns
update
