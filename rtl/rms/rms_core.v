module rms_core #(
    parameter integer IN_W       = 24,
    parameter integer ACC_W      = 64,
    parameter integer RMS_OUT_W  = 32,
    parameter integer WIN0_LEN   = 2000,
    parameter integer WIN1_LEN   = 2400,
    parameter integer CNT_W      = 12
)(
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_valid,
    input  wire                    i_win_sel,
    input  wire signed [IN_W-1:0]  i_data,
    output reg                     o_valid,
    output reg  [RMS_OUT_W-1:0]    o_data,
    output wire                    o_win_done,
    output wire [CNT_W-1:0]        o_dbg_sample_idx,
    output wire [CNT_W-1:0]        o_dbg_win_len,
    output wire                    o_dbg_sum_valid,
    output wire [ACC_W-1:0]        o_dbg_sum,
    output reg                     o_dbg_mean_valid,
    output reg  [ACC_W-1:0]        o_dbg_mean
);

wire [CNT_W-1:0] win_sample_idx;
wire [CNT_W-1:0] win_len;
wire             win_done;
wire             sum_valid;
wire [ACC_W-1:0] sum_data;
wire [31:0]      sqrt_out;
reg  [ACC_W-1:0] mean_reg;
reg              sqrt_start;

reg              out_valid_d1;

rms_window_ctrl #(
    .WIN0_LEN(WIN0_LEN),
    .WIN1_LEN(WIN1_LEN),
    .CNT_W(CNT_W)
) u_rms_window_ctrl (
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .i_valid(i_valid),
    .i_win_sel(i_win_sel),
    .o_win_done(win_done),
    .o_sample_idx(win_sample_idx),
    .o_win_len(win_len)
);

square_accum #(
    .IN_W(IN_W),
    .SQUARE_W(2*IN_W),
    .ACC_W(ACC_W)
) u_square_accum (
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .i_valid(i_valid),
    .i_win_done(win_done),
    .i_data(i_data),
    .o_sum_valid(sum_valid),
    .o_sum(sum_data)
);

sqrt_uint #(
    .IN_W(ACC_W),
    .OUT_W(32)
) u_sqrt_uint (
    .i_data(mean_reg),
    .o_sqrt(sqrt_out)
);

always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
        mean_reg         <= {ACC_W{1'b0}};
        o_dbg_mean       <= {ACC_W{1'b0}};
        o_dbg_mean_valid <= 1'b0;
        out_valid_d1     <= 1'b0;
        o_valid          <= 1'b0;
        o_data           <= {RMS_OUT_W{1'b0}};
    end else begin
        o_dbg_mean_valid <= 1'b0;
        o_valid          <= 1'b0;

       // % 1) sum_valid 当拍，锁存 mean
        if (sum_valid) begin
            if (i_win_sel == 1'b0)
                mean_reg <= sum_data / WIN0_LEN;
            else
                mean_reg <= sum_data / WIN1_LEN;

            if (i_win_sel == 1'b0)
                o_dbg_mean <= sum_data / WIN0_LEN;
            else
                o_dbg_mean <= sum_data / WIN1_LEN;

            o_dbg_mean_valid <= 1'b1;
        end

        //% 2) 把 sum_valid 延迟一拍，作为 RMS 输出 valid
        out_valid_d1 <= sum_valid;

        //% 3) 下一拍输出 sqrt(mean_reg)
        if (out_valid_d1) begin
            o_valid <= 1'b1;
            if (RMS_OUT_W >= 32)
                o_data <= {{(RMS_OUT_W-32){1'b0}}, sqrt_out};
            else
                o_data <= sqrt_out[RMS_OUT_W-1:0];
        end
    end
end

assign o_win_done       = win_done;
assign o_dbg_sample_idx = win_sample_idx;
assign o_dbg_win_len    = win_len;
assign o_dbg_sum_valid  = sum_valid;
assign o_dbg_sum        = sum_data;

endmodule
