module fir31_lp_sym #(
    parameter integer IN_W        = 16,
    parameter integer COEF_W      = 18,
    parameter integer TAPS        = 32,   // 31阶 FIR = 32 taps
    parameter integer ACC_W       = 40,
    parameter integer OUT_W       = 24,
    parameter integer OUT_SHIFT_R = 17,
    parameter integer DO_ROUND    = 1,
    parameter integer DO_SAT      = 1
)(
    input  wire                    i_clk,
    input  wire                    i_rst_n,
    input  wire                    i_valid,
    input  wire signed [IN_W-1:0]  i_data,
    output wire                    o_valid,
    output wire signed [OUT_W-1:0] o_data
);

    localparam integer HALF_TAPS = TAPS / 2;   // 32 -> 16
    localparam integer PAIR_W    = IN_W + 1;
    localparam integer PROD_W    = PAIR_W + COEF_W;

    reg signed [IN_W-1:0] sample_reg [0:TAPS-1];
    integer i;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            for (i = 0; i < TAPS; i = i + 1) begin
                sample_reg[i] <= {IN_W{1'b0}};
            end
        end else if (i_valid) begin
            sample_reg[0] <= i_data;
            for (i = 1; i < TAPS; i = i + 1) begin
                sample_reg[i] <= sample_reg[i-1];
            end
        end
    end

    wire signed [COEF_W-1:0] coef [0:TAPS-1];
    genvar gi;
    generate
        for (gi = 0; gi < TAPS; gi = gi + 1) begin : GEN_COEF_ROM
            fir31_coeff_rom #(
                .COEF_W(COEF_W)
            ) u_coef_rom (
                .addr (gi[4:0]),
                .coef (coef[gi])
            );
        end
    endgenerate

    wire signed [PAIR_W-1:0] pair_sum [0:HALF_TAPS-1];
    genvar gp;
    generate
        for (gp = 0; gp < HALF_TAPS; gp = gp + 1) begin : GEN_PAIR_SUM
            assign pair_sum[gp] = $signed(sample_reg[gp]) + $signed(sample_reg[TAPS-1-gp]);
        end
    endgenerate

    wire signed [PROD_W-1:0] pair_prod [0:HALF_TAPS-1];
    generate
        for (gp = 0; gp < HALF_TAPS; gp = gp + 1) begin : GEN_PAIR_PROD
            assign pair_prod[gp] = $signed(pair_sum[gp]) * $signed(coef[gp]);
        end
    endgenerate

    reg  signed [ACC_W-1:0] acc_comb;
    reg  signed [ACC_W-1:0] term_ext;
    integer k;
    always @(*) begin
        acc_comb = {ACC_W{1'b0}};
        for (k = 0; k < HALF_TAPS; k = k + 1) begin
            term_ext = {{(ACC_W-PROD_W){pair_prod[k][PROD_W-1]}}, pair_prod[k]};
            acc_comb = acc_comb + term_ext;
        end
    end

    reg signed [ACC_W-1:0] acc_reg;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            acc_reg <= {ACC_W{1'b0}};
        end else if (i_valid) begin
            acc_reg <= acc_comb;
        end
    end

    valid_pipe #(
        .LATENCY(1)
    ) u_valid_pipe (
        .i_clk   (i_clk),
        .i_rst_n (i_rst_n),
        .i_valid (i_valid),
        .o_valid (o_valid)
    );

    round_sat #(
        .IN_W     (ACC_W),
        .OUT_W    (OUT_W),
        .SHIFT_R  (OUT_SHIFT_R),
        .DO_ROUND (DO_ROUND),
        .DO_SAT   (DO_SAT)
    ) u_round_sat (
        .i_data (acc_reg),
        .o_data (o_data)
    );

endmodule
