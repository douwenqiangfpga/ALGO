module round_sat #(
    parameter integer IN_W     = 40,
    parameter integer OUT_W    = 24,
    parameter integer SHIFT_R  = 0,
    parameter integer DO_ROUND = 0,
    parameter integer DO_SAT   = 1
)(
    input  wire signed [IN_W-1:0]  i_data,
    output wire signed [OUT_W-1:0] o_data
);

    localparam integer SHIFTED_W = IN_W;

    // ------------------------------
    // Optional rounding before right shift
    // For signed arithmetic right shift, use symmetric half-LSB offset:
    //   positive : + 2^(SHIFT_R-1)
    //   negative : + 2^(SHIFT_R-1) - 1
    // This keeps truncation bias smaller than direct >>>.
    // ------------------------------
    wire signed [IN_W-1:0] round_bias;
    generate
        if (SHIFT_R > 0) begin : GEN_BIAS_SHIFT
            assign round_bias = (DO_ROUND != 0) ?
                                (i_data[IN_W-1] ?
                                 $signed(({{(IN_W-SHIFT_R){1'b0}}, 1'b0, {(SHIFT_R-1){1'b1}}})) :
                                 $signed(({{(IN_W-SHIFT_R){1'b0}}, 1'b1, {(SHIFT_R-1){1'b0}}})))
                                :
                                {IN_W{1'b0}};
        end else begin : GEN_BIAS_NOSHIFT
            assign round_bias = {IN_W{1'b0}};
        end
    endgenerate

    wire signed [IN_W-1:0] data_rounded = i_data + round_bias;
    wire signed [SHIFTED_W-1:0] data_shifted = data_rounded >>> SHIFT_R;

    // ------------------------------
    // Saturation limits for OUT_W signed
    // max_pos =  0 followed by (OUT_W-1) ones
    // min_neg =  1 followed by (OUT_W-1) zeros
    // ------------------------------
    wire signed [OUT_W-1:0] max_pos = {1'b0, {(OUT_W-1){1'b1}}};
    wire signed [OUT_W-1:0] min_neg = {1'b1, {(OUT_W-1){1'b0}}};

    // Overflow detection after shift:
    // if upper truncated bits are not a sign-extension of kept MSB, overflow happened.
    wire upper_all_same;
    generate
        if (SHIFTED_W > OUT_W) begin : GEN_OVF_CHK
            assign upper_all_same = (&data_shifted[SHIFTED_W-1:OUT_W]) |
                                    (~|data_shifted[SHIFTED_W-1:OUT_W]);
        end else begin : GEN_NO_OVF_CHK
            assign upper_all_same = 1'b1;
        end
    endgenerate

    wire overflow = (SHIFTED_W > OUT_W) ?
                    (~(upper_all_same &&
                       (data_shifted[SHIFTED_W-1] == data_shifted[OUT_W-1]))) :
                    1'b0;

    wire signed [OUT_W-1:0] data_trunc = data_shifted[OUT_W-1:0];

    assign o_data = (DO_SAT != 0) ?
                    (overflow ? (data_shifted[SHIFTED_W-1] ? min_neg : max_pos)
                              : data_trunc)
                    :
                    data_trunc;

endmodule
