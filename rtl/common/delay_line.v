module delay_line #(
    parameter integer DATA_W  = 16,
    parameter integer LATENCY = 1
)(
    input  wire                  i_clk,
    input  wire                  i_rst_n,
    input  wire [DATA_W-1:0]     i_data,
    output wire [DATA_W-1:0]     o_data
);

generate
    if (LATENCY == 0) begin : g_bypass
        assign o_data = i_data;
    end else begin : g_pipe
        reg [DATA_W-1:0] pipe_reg [0:LATENCY-1];
        integer k;

        always @(posedge i_clk or negedge i_rst_n) begin
            if (!i_rst_n) begin
                for (k = 0; k < LATENCY; k = k + 1) begin
                    pipe_reg[k] <= {DATA_W{1'b0}};
                end
            end else begin
                pipe_reg[0] <= i_data;
                for (k = 1; k < LATENCY; k = k + 1) begin
                    pipe_reg[k] <= pipe_reg[k-1];
                end
            end
        end

        assign o_data = pipe_reg[LATENCY-1];
    end
endgenerate

endmodule
