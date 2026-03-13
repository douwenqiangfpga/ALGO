module square_accum #(
    parameter integer IN_W      = 24,
    parameter integer SQUARE_W  = 48,
    parameter integer ACC_W     = 64
)(
    input  wire                     i_clk,
    input  wire                     i_rst_n,
    input  wire                     i_valid,
    input  wire                     i_win_done,
    input  wire signed [IN_W-1:0]   i_data,
    output reg                      o_sum_valid,
    output reg  [ACC_W-1:0]         o_sum
);

    reg  [ACC_W-1:0] acc_reg;

    wire signed [SQUARE_W-1:0] square_val_s;
    wire [SQUARE_W-1:0]        square_val_u;
    wire [ACC_W-1:0]           square_ext;
    wire [ACC_W-1:0]           acc_after_sample;

    assign square_val_s     = i_data * i_data;
    assign square_val_u     = square_val_s[SQUARE_W-1:0];
    assign square_ext       = {{(ACC_W-SQUARE_W){1'b0}}, square_val_u};
    assign acc_after_sample = i_valid ? (acc_reg + square_ext) : acc_reg;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            acc_reg     <= {ACC_W{1'b0}};
            o_sum_valid <= 1'b0;
            o_sum       <= {ACC_W{1'b0}};
        end else begin
            o_sum_valid <= 1'b0;

            if (i_win_done) begin
                // 兼容两种情况：
                // 1) i_valid 与 i_win_done 同拍：输出 acc_after_sample
                // 2) i_win_done 晚一拍：输出 acc_reg
                o_sum       <= acc_after_sample;
                o_sum_valid <= 1'b1;
                acc_reg     <= {ACC_W{1'b0}};
            end else if (i_valid) begin
                acc_reg <= acc_after_sample;
            end
        end
    end

endmodule