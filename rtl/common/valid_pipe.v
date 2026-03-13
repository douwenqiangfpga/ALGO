module valid_pipe #(
    parameter integer LATENCY = 1
)(
    input  wire i_clk,
    input  wire i_rst_n,
    input  wire i_valid,
    output wire o_valid
);

generate
    if (LATENCY == 0) begin : g_bypass
        assign o_valid = i_valid;
    end else begin : g_pipe
        reg [LATENCY-1:0] valid_reg;
        integer k;
        always @(posedge i_clk or negedge i_rst_n) begin
            if (!i_rst_n) begin
                valid_reg <= {LATENCY{1'b0}};
            end else begin
                valid_reg[0] <= i_valid;
                for (k = 1; k < LATENCY; k = k + 1) begin
                    valid_reg[k] <= valid_reg[k-1];
                end
            end
        end
        assign o_valid = valid_reg[LATENCY-1];
    end
endgenerate

endmodule
