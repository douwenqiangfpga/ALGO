module rms_window_ctrl #(
    parameter integer WIN0_LEN = 2000,
    parameter integer WIN1_LEN = 2400,
    parameter integer CNT_W    = 12
)(
    input  wire             i_clk,
    input  wire             i_rst_n,
    input  wire             i_valid,
    input  wire             i_win_sel,
    output reg              o_win_done,
    output reg [CNT_W-1:0]  o_sample_idx,
    output reg [CNT_W-1:0]  o_win_len
);

    wire [CNT_W-1:0] sel_win_len;
    assign sel_win_len = i_win_sel ? WIN1_LEN[CNT_W-1:0] : WIN0_LEN[CNT_W-1:0];

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_win_done   <= 1'b0;
            o_sample_idx <= {CNT_W{1'b0}};
            o_win_len    <= WIN0_LEN[CNT_W-1:0];
        end else begin
            o_win_done <= 1'b0;
            o_win_len  <= sel_win_len;

            if (i_valid) begin
                if (o_sample_idx == sel_win_len - 1'b1) begin
                    o_sample_idx <= {CNT_W{1'b0}};
                    o_win_done   <= 1'b1;
                end else begin
                    o_sample_idx <= o_sample_idx + 1'b1;
                end
            end
        end
    end

endmodule
