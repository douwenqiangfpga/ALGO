module rms_core #(
    parameter integer IN_W       = 24,
    parameter integer ACC_W      = 64,
    parameter integer RMS_OUT_W  = 32,
    parameter integer CNT_W      = 12,
    parameter integer WIN0_LEN   = 2000,
    parameter integer WIN1_LEN   = 2400
)(
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_valid,
    input  wire                    i_win_sel,
    input  wire signed [IN_W-1:0]  i_data,
    output reg                     o_valid,
    output reg  [RMS_OUT_W-1:0]    o_data,
    output wire                    o_win_done
);

    localparam integer SQUARE_W = IN_W * 2;

    wire [CNT_W-1:0]   win_len_w;
    wire [CNT_W-1:0]   sample_idx_w;
    wire               sum_valid_w;
    wire [ACC_W-1:0]   sum_w;
    reg  [ACC_W-1:0]   mean_reg;
    reg                mean_valid;
    wire [RMS_OUT_W-1:0] sqrt_w;

    rms_window_ctrl #(
        .WIN0_LEN(WIN0_LEN),
        .WIN1_LEN(WIN1_LEN),
        .CNT_W   (CNT_W)
    ) u_rms_window_ctrl (
        .i_clk       (i_clk),
        .i_rst_n     (i_rst_n),
        .i_valid     (i_valid),
        .i_win_sel   (i_win_sel),
        .o_win_done  (o_win_done),
        .o_sample_idx(sample_idx_w),
        .o_win_len   (win_len_w)
    );

    square_accum #(
        .IN_W    (IN_W),
        .SQUARE_W(SQUARE_W),
        .ACC_W   (ACC_W)
    ) u_square_accum (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        .i_valid    (i_valid),
        .i_win_done (o_win_done),
        .i_data     (i_data),
        .o_sum_valid(sum_valid_w),
        .o_sum      (sum_w)
    );

    sqrt_uint #(
        .IN_W (ACC_W),
        .OUT_W(RMS_OUT_W)
    ) u_sqrt_uint (
        .i_data(mean_reg),
        .o_sqrt(sqrt_w)
    );

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            mean_reg   <= {ACC_W{1'b0}};
            mean_valid <= 1'b0;
            o_valid    <= 1'b0;
            o_data     <= {RMS_OUT_W{1'b0}};
        end else begin
            mean_valid <= 1'b0;
            o_valid    <= 1'b0;

            if (sum_valid_w) begin
                if (i_win_sel)
                    mean_reg <= sum_w / WIN1_LEN;
                else
                    mean_reg <= sum_w / WIN0_LEN;
                mean_valid <= 1'b1;
            end

            if (mean_valid) begin
                o_data  <= sqrt_w;
                o_valid <= 1'b1;
            end
        end
    end

endmodule
