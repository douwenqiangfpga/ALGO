module fir_cic_rms_top (
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_adc_valid,
    input  wire signed [15:0]      i_adc_data,
    input  wire                    i_rms_win_sel,
    output wire                    o_fir_valid,
    output wire signed [23:0]      o_fir_data,
    output wire                    o_cic_valid,
    output wire signed [23:0]      o_cic_data,
    output wire                    o_rms_valid,
    output wire [31:0]             o_rms_data,
    output wire                    o_rms_win_done,
    output wire [3:0]              o_dbg_cic_decim_cnt,
    output wire                    o_dbg_cic_decim_valid,
    output wire signed [39:0]      o_dbg_cic_decim_data,
    output wire [11:0]             o_dbg_rms_sample_idx,
    output wire [11:0]             o_dbg_rms_win_len,
    output wire                    o_dbg_rms_sum_valid,
    output wire [63:0]             o_dbg_rms_sum,
    output wire                    o_dbg_rms_mean_valid,
    output wire [63:0]             o_dbg_rms_mean
);

    fir31_lp_sym u_fir31_lp_sym (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_valid(i_adc_valid),
        .i_data(i_adc_data),
        .o_valid(o_fir_valid),
        .o_data(o_fir_data)
    );

    cic_decimator_n4_r10 u_cic_decimator_n4_r10 (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_valid(o_fir_valid),
        .i_data(o_fir_data),
        .o_valid(o_cic_valid),
        .o_data(o_cic_data),
        .o_dbg_decim_cnt(o_dbg_cic_decim_cnt),
        .o_dbg_decim_valid(o_dbg_cic_decim_valid),
        .o_dbg_decim_data(o_dbg_cic_decim_data)
    );

    rms_core u_rms_core (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        .i_valid(o_cic_valid),
        .i_win_sel(i_rms_win_sel),
        .i_data(o_cic_data),
        .o_valid(o_rms_valid),
        .o_data(o_rms_data),
        .o_win_done(o_rms_win_done),
        .o_dbg_sample_idx(o_dbg_rms_sample_idx),
        .o_dbg_win_len(o_dbg_rms_win_len),
        .o_dbg_sum_valid(o_dbg_rms_sum_valid),
        .o_dbg_sum(o_dbg_rms_sum),
        .o_dbg_mean_valid(o_dbg_rms_mean_valid),
        .o_dbg_mean(o_dbg_rms_mean)
    );

endmodule
