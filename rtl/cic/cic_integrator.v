module cic_integrator #(
    parameter integer DATA_W = 40
)(
    input  wire                     i_clk,
    input  wire                     i_rst_n,
    input  wire                     i_valid,
    input  wire signed [DATA_W-1:0] i_data,
    output reg                      o_valid,
    output reg  signed [DATA_W-1:0] o_data
);

    reg signed [DATA_W-1:0] acc_reg;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            acc_reg  <= {DATA_W{1'b0}};
            o_data   <= {DATA_W{1'b0}};
            o_valid  <= 1'b0;
        end else begin
            o_valid <= 1'b0;

            if (i_valid) begin
                acc_reg <= acc_reg + i_data;
                o_data  <= acc_reg + i_data;
                o_valid <= 1'b1;
            end
        end
    end

endmodule
