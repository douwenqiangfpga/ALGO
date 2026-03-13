`timescale 1ns/1ps

module tb_fir31_lp_sym;

    localparam integer CLK_PERIOD_NS = 10;
    localparam integer IN_W          = 16;
    localparam integer OUT_W         = 24;
    localparam integer SAMPLE_GAP    = 8;   // 100MHz clk -> 1 valid every 8 cycles ~= 12.5MHz demo rate
    localparam integer NUM_SAMPLES   = 128;

    reg                        i_clk;
    reg                        i_rst_n;
    reg                        i_valid;
    reg  signed [IN_W-1:0]     i_data;
    wire                       o_valid;
    wire signed [OUT_W-1:0]    o_data;

    integer cyc_cnt;
    integer sample_cnt;
    integer out_cnt;
    real    pi;
    real    amp;
    real    fin_hz;
    real    fs_valid_hz;
    real    t_sec;
    real    x_real;
    integer sample_int;

    fir31_lp_sym #(
        .IN_W       (IN_W),
        .COEF_W     (18),
        .TAPS       (32),
        .ACC_W      (40),
        .OUT_W      (OUT_W),
        .OUT_SHIFT_R(17),
        .DO_ROUND   (1),
        .DO_SAT     (1)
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
        forever #(CLK_PERIOD_NS/2) i_clk = ~i_clk;
    end

    initial begin
        pi          = 3.14159265358979323846;
        amp         = 12000.0;
        fin_hz      = 100000.0;
        fs_valid_hz = 100000000.0 / SAMPLE_GAP;
    end

    initial begin
        i_rst_n = 1'b0;
        i_valid = 1'b0;
        i_data  = '0;
        cyc_cnt = 0;
        sample_cnt = 0;
        out_cnt = 0;

        repeat (10) @(posedge i_clk);
        i_rst_n = 1'b1;
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            cyc_cnt    <= 0;
            sample_cnt <= 0;
            i_valid    <= 1'b0;
            i_data     <= '0;
        end else begin
            if (sample_cnt < NUM_SAMPLES) begin
                if (cyc_cnt == SAMPLE_GAP-1) begin
                    cyc_cnt <= 0;
                    i_valid <= 1'b1;

                    t_sec      = sample_cnt / fs_valid_hz;
                    x_real     = amp * $sin(2.0*pi*fin_hz*t_sec);
                    sample_int = $rtoi(x_real);
                    i_data     <= sample_int[IN_W-1:0];
                    sample_cnt <= sample_cnt + 1;
                end else begin
                    cyc_cnt <= cyc_cnt + 1;
                    i_valid <= 1'b0;
                end
            end else begin
                i_valid <= 1'b0;
            end
        end
    end

    always @(posedge i_clk) begin
        if (i_rst_n && i_valid) begin
            $display("[%0t] IN  sample=%0d data=%0d", $time, sample_cnt-1, i_data);
        end

        if (i_rst_n && o_valid) begin
            out_cnt <= out_cnt + 1;
            $display("[%0t] OUT idx=%0d data=%0d", $time, out_cnt, o_data);
        end
    end

    reg i_valid_d1;
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            i_valid_d1 <= 1'b0;
        end else begin
            i_valid_d1 <= i_valid;
            if (o_valid !== i_valid_d1) begin
                $display("[%0t] ERROR: o_valid mismatch, got=%0b expect=%0b", $time, o_valid, i_valid_d1);
                $stop;
            end
        end
    end

    initial begin
        wait(i_rst_n == 1'b1);
        wait(sample_cnt == NUM_SAMPLES);
        repeat (40) @(posedge i_clk);
        $display("TB finished. sample_cnt=%0d out_cnt=%0d", sample_cnt, out_cnt);
        $finish;
    end

endmodule
