module cic_decimator_n4_r10 #(
    parameter integer IN_W      = 24,
    parameter integer STAGE_W   = 40,
    parameter integer OUT_W     = 24,
    parameter integer N_STAGE   = 4,
    parameter integer DECIM_R   = 10,
    parameter integer DELAY_M   = 1,
    parameter integer SHIFT_R   = 0
)(
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_valid,
    input  wire signed [IN_W-1:0]  i_data,
    output wire                    o_valid,
    output wire signed [OUT_W-1:0] o_data
);

    localparam integer CNT_W = 4; // enough for DECIM_R=10

    // ------------------------------------------------------------------------
    // Input sign extension to stage width
    // ------------------------------------------------------------------------
    wire signed [STAGE_W-1:0] in_ext;
    assign in_ext = {{(STAGE_W-IN_W){i_data[IN_W-1]}}, i_data};

    // ------------------------------------------------------------------------
    // 4-stage integrator chain
    // ------------------------------------------------------------------------
    wire                    int_vld [0:N_STAGE-1];
    wire signed [STAGE_W-1:0] int_dat [0:N_STAGE-1];

    genvar gi;
    generate
        for (gi = 0; gi < N_STAGE; gi = gi + 1) begin : G_INT
            if (gi == 0) begin : G_INT0
                cic_integrator #(
                    .DATA_W(STAGE_W)
                ) u_cic_integrator (
                    .i_clk   (i_clk),
                    .i_rst_n (i_rst_n),
                    .i_valid (i_valid),
                    .i_data  (in_ext),
                    .o_valid (int_vld[gi]),
                    .o_data  (int_dat[gi])
                );
            end else begin : G_INTN
                cic_integrator #(
                    .DATA_W(STAGE_W)
                ) u_cic_integrator (
                    .i_clk   (i_clk),
                    .i_rst_n (i_rst_n),
                    .i_valid (int_vld[gi-1]),
                    .i_data  (int_dat[gi-1]),
                    .o_valid (int_vld[gi]),
                    .o_data  (int_dat[gi])
                );
            end
        end
    endgenerate

    // ------------------------------------------------------------------------
    // Decimation control: pick one sample for every DECIM_R valid integrator
    // outputs. The selected sample is captured into decim_data and then sent
    // to the comb chain with decim_valid as a 1-cycle pulse.
    // ------------------------------------------------------------------------
    reg [CNT_W-1:0] decim_cnt;
    reg             decim_valid;
    reg signed [STAGE_W-1:0] decim_data;

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            decim_cnt   <= {CNT_W{1'b0}};
            decim_valid <= 1'b0;
            decim_data  <= {STAGE_W{1'b0}};
        end else begin
            decim_valid <= 1'b0;

            if (int_vld[N_STAGE-1]) begin
                if (decim_cnt == DECIM_R-1) begin
                    decim_cnt   <= {CNT_W{1'b0}};
                    decim_valid <= 1'b1;
                    decim_data  <= int_dat[N_STAGE-1];
                end else begin
                    decim_cnt <= decim_cnt + 1'b1;
                end
            end
        end
    end

    // ------------------------------------------------------------------------
    // 4-stage comb chain, only updated at decimated rate
    // ------------------------------------------------------------------------
    wire                      comb_vld [0:N_STAGE-1];
    wire signed [STAGE_W-1:0] comb_dat [0:N_STAGE-1];

    generate
        for (gi = 0; gi < N_STAGE; gi = gi + 1) begin : G_COMB
            if (gi == 0) begin : G_COMB0
                cic_comb #(
                    .DATA_W (STAGE_W),
                    .DELAY_M(DELAY_M)
                ) u_cic_comb (
                    .i_clk   (i_clk),
                    .i_rst_n (i_rst_n),
                    .i_valid (decim_valid),
                    .i_data  (decim_data),
                    .o_valid (comb_vld[gi]),
                    .o_data  (comb_dat[gi])
                );
            end else begin : G_COMBN
                cic_comb #(
                    .DATA_W (STAGE_W),
                    .DELAY_M(DELAY_M)
                ) u_cic_comb (
                    .i_clk   (i_clk),
                    .i_rst_n (i_rst_n),
                    .i_valid (comb_vld[gi-1]),
                    .i_data  (comb_dat[gi-1]),
                    .o_valid (comb_vld[gi]),
                    .o_data  (comb_dat[gi])
                );
            end
        end
    endgenerate

    // ------------------------------------------------------------------------
    // Output scaling / saturation
    // ------------------------------------------------------------------------
    round_sat #(
        .IN_W    (STAGE_W),
        .OUT_W   (OUT_W),
        .SHIFT_R (SHIFT_R),
        .DO_ROUND(1),
        .DO_SAT  (1)
    ) u_round_sat (
        .i_data(comb_dat[N_STAGE-1]),
        .o_data(o_data)
    );

    assign o_valid = comb_vld[N_STAGE-1];

endmodule
