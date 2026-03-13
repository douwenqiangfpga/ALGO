module cic_decimator_n4_r10 #(
    parameter integer IN_W      = 24,
    parameter integer STAGE_W   = 40,
    parameter integer OUT_W     = 24,
    parameter integer DECIM_R   = 10,
    parameter integer SHIFT_R   = 8
)(
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_valid,
    input  wire signed [IN_W-1:0]  i_data,
    output wire                    o_valid,
    output wire signed [OUT_W-1:0] o_data,
    output wire [3:0]              o_dbg_decim_cnt,
    output wire                    o_dbg_decim_valid,
    output wire signed [STAGE_W-1:0] o_dbg_decim_data
);

    localparam integer N_STAGE = 4;

    wire signed [STAGE_W-1:0] din_ext = {{(STAGE_W-IN_W){i_data[IN_W-1]}}, i_data};

    reg signed [STAGE_W-1:0] intg [0:N_STAGE-1];
    reg [3:0] dec_cnt;
    reg decim_fire;
    reg signed [STAGE_W-1:0] decim_data;

    reg signed [STAGE_W-1:0] comb_delay [0:N_STAGE-1];
    reg signed [STAGE_W-1:0] comb_stage [0:N_STAGE-1];
    reg comb_valid;

    integer k;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            for (k = 0; k < N_STAGE; k = k + 1) begin
                intg[k]      <= '0;
                comb_delay[k] <= '0;
                comb_stage[k] <= '0;
            end
            dec_cnt    <= 4'd0;
            decim_fire <= 1'b0;
            decim_data <= '0;
            comb_valid <= 1'b0;
        end else begin
            decim_fire <= 1'b0;
            comb_valid <= 1'b0;

            if (i_valid) begin
                intg[0] <= intg[0] + din_ext;
                for (k = 1; k < N_STAGE; k = k + 1) begin
                    intg[k] <= intg[k] + intg[k-1];
                end

                if (dec_cnt == DECIM_R-1) begin
                    dec_cnt    <= 4'd0;
                    decim_fire <= 1'b1;
                    decim_data <= intg[N_STAGE-1];

                    comb_stage[0] <= intg[N_STAGE-1] - comb_delay[0];
                    comb_delay[0] <= intg[N_STAGE-1];
                    for (k = 1; k < N_STAGE; k = k + 1) begin
                        comb_stage[k] <= comb_stage[k-1] - comb_delay[k];
                        comb_delay[k] <= comb_stage[k-1];
                    end
                    comb_valid <= 1'b1;
                end else begin
                    dec_cnt <= dec_cnt + 4'd1;
                end
            end
        end
    end

    assign o_dbg_decim_cnt   = dec_cnt;
    assign o_dbg_decim_valid = decim_fire;
    assign o_dbg_decim_data  = decim_data;

    round_sat #(
        .IN_W(STAGE_W),
        .OUT_W(OUT_W),
        .SHIFT_R(SHIFT_R),
        .DO_ROUND(1),
        .DO_SAT(1)
    ) u_round_sat (
        .i_data(comb_stage[N_STAGE-1]),
        .o_data(o_data)
    );

    assign o_valid = comb_valid;

endmodule
