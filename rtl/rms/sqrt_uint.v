module sqrt_uint #(
    parameter integer IN_W  = 64,
    parameter integer OUT_W = 32
)(
    input  wire [IN_W-1:0]  i_data,
    output wire [OUT_W-1:0] o_sqrt
);

    function [OUT_W-1:0] fn_isqrt;
        input [IN_W-1:0] din;
        integer k;
        reg [OUT_W-1:0] root;
        reg [OUT_W-1:0] trial;
        reg [(2*OUT_W)-1:0] trial_sq;
        begin
            root = {OUT_W{1'b0}};
            for (k = OUT_W-1; k >= 0; k = k - 1) begin
                trial = root | ({ {(OUT_W-1){1'b0}}, 1'b1 } << k);
                trial_sq = trial * trial;
                if (trial_sq[IN_W-1:0] <= din)
                    root = trial;
            end
            fn_isqrt = root;
        end
    endfunction

    assign o_sqrt = fn_isqrt(i_data);

endmodule
