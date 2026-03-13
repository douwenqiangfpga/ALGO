`timescale 1ns/1ps

module tb_rms_core;

    localparam integer IN_W      = 24;
    localparam integer ACC_W     = 64;
    localparam integer RMS_OUT_W = 32;

    reg                    i_clk;
    reg                    i_rst_n;
    reg                    i_valid;
    reg                    i_win_sel;
    reg  signed [IN_W-1:0] i_data;
    wire                   o_valid;
    wire [RMS_OUT_W-1:0]   o_data;
    wire                   o_win_done;

    integer sample_cnt;
    integer rms_cnt;
    integer cyc;
    integer lut_idx;
    reg signed [15:0] sine_lut [0:31];

    rms_core #(
        .IN_W      (IN_W),
        .ACC_W     (ACC_W),
        .RMS_OUT_W (RMS_OUT_W),
        .CNT_W     (12),
        .WIN0_LEN  (2000),
        .WIN1_LEN  (2400)
    ) dut (
        .i_clk    (i_clk),
        .i_rst_n  (i_rst_n),
        .i_valid  (i_valid),
        .i_win_sel(i_win_sel),
        .i_data   (i_data),
        .o_valid  (o_valid),
        .o_data   (o_data),
        .o_win_done(o_win_done)
    );

    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk; // 100 MHz
    end

    initial begin
        sine_lut[ 0]=16'sd0;     sine_lut[ 1]=16'sd1951;
        sine_lut[ 2]=16'sd3827;  sine_lut[ 3]=16'sd5556;
        sine_lut[ 4]=16'sd7071;  sine_lut[ 5]=16'sd8315;
        sine_lut[ 6]=16'sd9239;  sine_lut[ 7]=16'sd9808;
        sine_lut[ 8]=16'sd10000; sine_lut[ 9]=16'sd9808;
        sine_lut[10]=16'sd9239;  sine_lut[11]=16'sd8315;
        sine_lut[12]=16'sd7071;  sine_lut[13]=16'sd5556;
        sine_lut[14]=16'sd3827;  sine_lut[15]=16'sd1951;
        sine_lut[16]=16'sd0;     sine_lut[17]=-16'sd1951;
        sine_lut[18]=-16'sd3827; sine_lut[19]=-16'sd5556;
        sine_lut[20]=-16'sd7071; sine_lut[21]=-16'sd8315;
        sine_lut[22]=-16'sd9239; sine_lut[23]=-16'sd9808;
        sine_lut[24]=-16'sd10000;sine_lut[25]=-16'sd9808;
        sine_lut[26]=-16'sd9239; sine_lut[27]=-16'sd8315;
        sine_lut[28]=-16'sd7071; sine_lut[29]=-16'sd5556;
        sine_lut[30]=-16'sd3827; sine_lut[31]=-16'sd1951;
    end

    initial begin
        i_rst_n    = 1'b0;
        i_valid    = 1'b0;
        i_win_sel  = 1'b0; // 2000 point window first
        i_data     = '0;
        sample_cnt = 0;
        rms_cnt    = 0;
        cyc        = 0;
        lut_idx    = 0;

        repeat (20) @(posedge i_clk);
        i_rst_n = 1'b1;

        for (cyc = 0; cyc < 5500; cyc = cyc + 1) begin
            @(posedge i_clk);
            if ((cyc % 8) == 0) begin
                i_valid <= 1'b1;
                i_data  <= $signed({{(IN_W-16){sine_lut[lut_idx][15]}}, sine_lut[lut_idx]});
                lut_idx = (lut_idx + 1) % 32;
                sample_cnt = sample_cnt + 1;
            end else begin
                i_valid <= 1'b0;
                i_data  <= i_data;
            end

            if (sample_cnt == 2600)
                i_win_sel <= 1'b1; // switch to 2400 window
        end

        repeat (50) @(posedge i_clk);
        $display("TB finished. sample_cnt=%0d rms_cnt=%0d", sample_cnt, rms_cnt);
        $finish;
    end

    always @(posedge i_clk) begin
        if (o_win_done)
            $display("[%0t] WIN_DONE sel=%0d", $time, i_win_sel);

        if (o_valid) begin
            rms_cnt <= rms_cnt + 1;
            $display("[%0t] RMS_VALID data=%0d", $time, o_data);
        end
    end

endmodule
