module fir31_coeff_rom #(
    parameter integer COEF_W = 18
)(
    input  wire [4:0] addr,
    output reg  signed [COEF_W-1:0] coef
);

// 31阶 FIR = 32 taps
// 当前仍为占位系数：中心附近两个抽头各 0.5，其余为 0。
// 后续请用 MATLAB 生成的 32 个正式系数替换 C00~C31。
localparam signed [COEF_W-1:0] C00 = 18'sd1359;
localparam signed [COEF_W-1:0] C01 = 18'sd1231;
localparam signed [COEF_W-1:0] C02 = 18'sd1346;
localparam signed [COEF_W-1:0] C03 = 18'sd2013;
localparam signed [COEF_W-1:0] C04 = 18'sd2264;
localparam signed [COEF_W-1:0] C05 = 18'sd2968;
localparam signed [COEF_W-1:0] C06 = 18'sd3317;
localparam signed [COEF_W-1:0] C07 = 18'sd4013;
localparam signed [COEF_W-1:0] C08 = 18'sd4405;
localparam signed [COEF_W-1:0] C09 = 18'sd5039;
localparam signed [COEF_W-1:0] C10 = 18'sd5411;
localparam signed [COEF_W-1:0] C11 = 18'sd5918;
localparam signed [COEF_W-1:0] C12 = 18'sd6208;
localparam signed [COEF_W-1:0] C13 = 18'sd6539;
localparam signed [COEF_W-1:0] C14 = 18'sd6696;
localparam signed [COEF_W-1:0] C15 = 18'sd6811;  // 0.5 in Q1.17
localparam signed [COEF_W-1:0] C16 = 18'sd6811;  // 0.5 in Q1.17
localparam signed [COEF_W-1:0] C17 = 18'sd6696;
localparam signed [COEF_W-1:0] C18 = 18'sd6539;
localparam signed [COEF_W-1:0] C19 = 18'sd6208;
localparam signed [COEF_W-1:0] C20 = 18'sd5918;
localparam signed [COEF_W-1:0] C21 = 18'sd5411;
localparam signed [COEF_W-1:0] C22 = 18'sd5039;
localparam signed [COEF_W-1:0] C23 = 18'sd4405;
localparam signed [COEF_W-1:0] C24 = 18'sd4013;
localparam signed [COEF_W-1:0] C25 = 18'sd3317;
localparam signed [COEF_W-1:0] C26 = 18'sd2968;
localparam signed [COEF_W-1:0] C27 = 18'sd2264;
localparam signed [COEF_W-1:0] C28 = 18'sd2013;
localparam signed [COEF_W-1:0] C29 = 18'sd1346;
localparam signed [COEF_W-1:0] C30 = 18'sd1231;
localparam signed [COEF_W-1:0] C31 = 18'sd1359;

always @(*) begin
    case (addr)
        5'd0  : coef = C00;
        5'd1  : coef = C01;
        5'd2  : coef = C02;
        5'd3  : coef = C03;
        5'd4  : coef = C04;
        5'd5  : coef = C05;
        5'd6  : coef = C06;
        5'd7  : coef = C07;
        5'd8  : coef = C08;
        5'd9  : coef = C09;
        5'd10 : coef = C10;
        5'd11 : coef = C11;
        5'd12 : coef = C12;
        5'd13 : coef = C13;
        5'd14 : coef = C14;
        5'd15 : coef = C15;
        5'd16 : coef = C16;
        5'd17 : coef = C17;
        5'd18 : coef = C18;
        5'd19 : coef = C19;
        5'd20 : coef = C20;
        5'd21 : coef = C21;
        5'd22 : coef = C22;
        5'd23 : coef = C23;
        5'd24 : coef = C24;
        5'd25 : coef = C25;
        5'd26 : coef = C26;
        5'd27 : coef = C27;
        5'd28 : coef = C28;
        5'd29 : coef = C29;
        5'd30 : coef = C30;
        5'd31 : coef = C31;
        default: coef = {COEF_W{1'b0}};
    endcase
end

endmodule
