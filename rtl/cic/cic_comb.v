module cic_comb #(
    parameter integer DATA_W = 40,
    parameter integer DELAY_M = 1
)(
    input  wire                     i_clk,
    input  wire                     i_rst_n,
    input  wire                     i_valid,
    input  wire signed [DATA_W-1:0] i_data,
    output reg                      o_valid,
    output reg  signed [DATA_W-1:0] o_data
);

    integer k;
    reg signed [DATA_W-1:0] dly_line [0:DELAY_M-1];
    reg signed [DATA_W-1:0] delayed_data;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            o_valid       <= 1'b0;
            o_data        <= {DATA_W{1'b0}};
            delayed_data  <= {DATA_W{1'b0}};
            for (k = 0; k < DELAY_M; k = k + 1) begin
                dly_line[k] <= {DATA_W{1'b0}};
            end
        end else begin
            o_valid <= 1'b0;

            if (i_valid) begin
                delayed_data <= dly_line[DELAY_M-1];

                dly_line[0] <= i_data;
                for (k = 1; k < DELAY_M; k = k + 1) begin
                    dly_line[k] <= dly_line[k-1];
                end

                o_data  <= i_data - dly_line[DELAY_M-1];
                o_valid <= 1'b1;
            end
        end
    end

endmodule
