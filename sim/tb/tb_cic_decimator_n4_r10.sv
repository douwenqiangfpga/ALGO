`timescale 1ns/1ps

module tb_cic_decimator_n4_r10;

    localparam integer IN_W    = 24;
    localparam integer STAGE_W = 40;
    localparam integer OUT_W   = 24;

    reg                     i_clk;
    reg                     i_rst_n;
    reg                     i_valid;
    reg signed [IN_W-1:0]   i_data;
    wire                    o_valid;
    wire signed [OUT_W-1:0] o_data;

    integer in_cnt;
    integer out_cnt;
    integer sample_idx;
    integer adc_valid_div;
    integer phase_acc;
    integer sine_lut [0:31];
    integer expected_min;
    integer expected_max;

    cic_decimator_n4_r10 #(
        .IN_W    (IN_W),
        .STAGE_W (STAGE_W),
        .OUT_W   (OUT_W),
        .N_STAGE (4),
        .DECIM_R (10),
        .DELAY_M (1),
        .SHIFT_R (0)
    ) dut (
        .i_clk   (i_clk),
        .i_rst_n (i_rst_n),
        .i_valid (i_valid),
        .i_data  (i_data),
        .o_valid (o_valid),
        .o_data  (o_data)
    );

    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;   // 100 MHz
    end

    initial begin
        sine_lut[ 0] =     0;
        sine_lut[ 1] =  1951;
        sine_lut[ 2] =  3827;
        sine_lut[ 3] =  5556;
        sine_lut[ 4] =  7071;
        sine_lut[ 5] =  8315;
        sine_lut[ 6] =  9239;
        sine_lut[ 7] =  9808;
        sine_lut[ 8] = 10000;
        sine_lut[ 9] =  9808;
        sine_lut[10] =  9239;
        sine_lut[11] =  8315;
        sine_lut[12] =  7071;
        sine_lut[13] =  5556;
        sine_lut[14] =  3827;
        sine_lut[15] =  1951;
        sine_lut[16] =     0;
        sine_lut[17] = -1951;
        sine_lut[18] = -3827;
        sine_lut[19] = -5556;
        sine_lut[20] = -7071;
        sine_lut[21] = -8315;
        sine_lut[22] = -9239;
        sine_lut[23] = -9808;
        sine_lut[24] = -10000;
        sine_lut[25] = -9808;
        sine_lut[26] = -9239;
        sine_lut[27] = -8315;
        sine_lut[28] = -7071;
        sine_lut[29] = -5556;
        sine_lut[30] = -3827;
        sine_lut[31] = -1951;
    end

    initial begin
        i_rst_n      = 1'b0;
        i_valid      = 1'b0;
        i_data       = {IN_W{1'b0}};
        in_cnt       = 0;
        out_cnt      = 0;
        sample_idx   = 0;
        adc_valid_div= 0;
        phase_acc    = 0;

        repeat (20) @(posedge i_clk);
        i_rst_n = 1'b1;

        // 产生 1.2 MHz 等效数据有效：100 MHz / 83 ~= 1.205 MHz
        repeat (6000) begin
            @(posedge i_clk);
            if (adc_valid_div == 82) begin
                adc_valid_div <= 0;
                i_valid <= 1'b1;
                i_data  <= sine_lut[phase_acc[4:0]];
                phase_acc <= phase_acc + 1;
            end else begin
                adc_valid_div <= adc_valid_div + 1;
                i_valid <= 1'b0;
                i_data  <= i_data;
            end
        end

        repeat (50) @(posedge i_clk);

        $display("----------------------------------------------");
        $display("CIC TB summary:");
        $display("  input valid count  = %0d", in_cnt);
        $display("  output valid count = %0d", out_cnt);
        if (out_cnt > 0) begin
            expected_min = in_cnt / 11;
            expected_max = in_cnt / 9;
            $display("  expected out range ~ [%0d, %0d]", expected_min, expected_max);
            if ((out_cnt < expected_min) || (out_cnt > expected_max)) begin
                $display("ERROR: decimation ratio looks wrong.");
                $stop;
            end else begin
                $display("PASS: decimation ratio looks reasonable.");
            end
        end else begin
            $display("ERROR: no CIC output valid detected.");
            $stop;
        end
        $display("----------------------------------------------");
        $finish;
    end

    always @(posedge i_clk) begin
        if (!i_rst_n) begin
            in_cnt  <= 0;
            out_cnt <= 0;
        end else begin
            if (i_valid) begin
                in_cnt <= in_cnt + 1;
                sample_idx <= sample_idx + 1;
                if ((in_cnt < 20) || ((in_cnt % 100) == 0)) begin
                    $display("[%0t] IN  cnt=%0d data=%0d", $time, in_cnt, $signed(i_data));
                end
            end

            if (o_valid) begin
                out_cnt <= out_cnt + 1;
                $display("[%0t] OUT cnt=%0d data=%0d", $time, out_cnt, $signed(o_data));
            end
        end
    end

endmodule
