`timescale 1ns/1ps

module tb_fir_cic_rms_top;

    reg         i_clk;
    reg         i_rst_n;
    reg         i_adc_valid;
    reg  [15:0] i_adc_data;
    reg         i_rms_win_sel;

    wire        o_fir_valid;
    wire signed [23:0] o_fir_data;
    wire        o_cic_valid;
    wire signed [23:0] o_cic_data;
    wire        o_rms_valid;
    wire [31:0] o_rms_data;
    wire        o_rms_win_done;

    wire [3:0]  o_dbg_cic_decim_cnt;
    wire        o_dbg_cic_decim_valid;
    wire signed [39:0] o_dbg_cic_decim_data;
    wire [11:0] o_dbg_rms_sample_idx;
    wire [11:0] o_dbg_rms_win_len;
    wire        o_dbg_rms_sum_valid;
    wire [63:0] o_dbg_rms_sum;
    wire        o_dbg_rms_mean_valid;
    wire [47:0] o_dbg_rms_mean;

    integer adc_evt_cnt;
    integer fir_evt_cnt;
    integer cic_evt_cnt;
    integer rms_evt_cnt;

    integer samp_idx;
    real    pi_v;
    real    fs_adc;
    real    fin;
    real    amp;
    real    rv;
    integer qv;

    integer f_fir;
    integer f_cic;
    integer f_rms;

    //
    integer rms_win_done_cnt;
    integer rms_sum_valid_cnt;
    integer rms_mean_valid_cnt;
    integer rms_valid_cnt;

    fir_cic_rms_top u_top (
        .i_clk                 (i_clk),
        .i_rst_n               (i_rst_n),
        .i_adc_valid           (i_adc_valid),
        .i_adc_data            (i_adc_data),
        .i_rms_win_sel         (i_rms_win_sel),

        .o_fir_valid           (o_fir_valid),
        .o_fir_data            (o_fir_data),
        .o_cic_valid           (o_cic_valid),
        .o_cic_data            (o_cic_data),
        .o_rms_valid           (o_rms_valid),
        .o_rms_data            (o_rms_data),
        .o_rms_win_done        (o_rms_win_done),

        .o_dbg_cic_decim_cnt   (o_dbg_cic_decim_cnt),
        .o_dbg_cic_decim_valid (o_dbg_cic_decim_valid),
        .o_dbg_cic_decim_data  (o_dbg_cic_decim_data),
        .o_dbg_rms_sample_idx  (o_dbg_rms_sample_idx),
        .o_dbg_rms_win_len     (o_dbg_rms_win_len),
        .o_dbg_rms_sum_valid   (o_dbg_rms_sum_valid),
        .o_dbg_rms_sum         (o_dbg_rms_sum),
        .o_dbg_rms_mean_valid  (o_dbg_rms_mean_valid),
        .o_dbg_rms_mean        (o_dbg_rms_mean)
    );

    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk; // 100 MHz
    end

    initial begin
        i_rst_n       = 1'b0;
        i_adc_valid   = 1'b0;
        i_adc_data    = 16'sd0;
        i_rms_win_sel = 1'b0;

        adc_evt_cnt = 0;
        fir_evt_cnt = 0;
        cic_evt_cnt = 0;
        rms_evt_cnt = 0;

        rms_win_done_cnt   = 0;
        rms_sum_valid_cnt  = 0;
        rms_mean_valid_cnt = 0;
        rms_valid_cnt      = 0;

        samp_idx = 0;
        pi_v     = 3.141592653589793;
        fs_adc   = 1.2e6;
        amp      = 12000.0;

        f_fir = $fopen("sim/out/fir_out_rtl.txt", "w");
        f_cic = $fopen("sim/out/cic_out_rtl.txt", "w");
        f_rms = $fopen("sim/out/rms_out_rtl.txt", "w");

        if (f_fir == 0 || f_cic == 0 || f_rms == 0) begin
            $display("ERROR: failed to open one or more output files.");
            $stop;
        end

        repeat(20) @(posedge i_clk);
        i_rst_n = 1'b1;

        // 先跑 60Hz，对应 2000 点窗口
        fin = 60.0;
        i_rms_win_sel = 1'b0;
        repeat(30000) begin
            drive_one_adc_sample;
        end

        // 再跑 50Hz，对应 2400 点窗口
        fin = 50.0;
        i_rms_win_sel = 1'b1;
        repeat(30000) begin
            drive_one_adc_sample;
        end

        repeat(2000) @(posedge i_clk);

        $display("==========================================");
        $display("TOP TB summary:");
        $display("adc_evt_cnt = %0d", adc_evt_cnt);
        $display("fir_evt_cnt = %0d", fir_evt_cnt);
        $display("cic_evt_cnt = %0d", cic_evt_cnt);
        $display("rms_evt_cnt = %0d", rms_evt_cnt);
        $display("==========================================");

        $display("rms_win_done_cnt   = %0d", rms_win_done_cnt);
        $display("rms_sum_valid_cnt  = %0d", rms_sum_valid_cnt);
        $display("rms_mean_valid_cnt = %0d", rms_mean_valid_cnt);
        $display("rms_valid_cnt      = %0d", rms_valid_cnt);

        $fclose(f_fir);
        $fclose(f_cic);
        $fclose(f_rms);

        $stop;
    end

    task drive_one_adc_sample;
    begin
        repeat(83) @(posedge i_clk);

        rv = amp * $sin(2.0*pi_v*fin*samp_idx/fs_adc);
        qv = $rtoi(rv);

        @(posedge i_clk);
        i_adc_valid <= 1'b1;
        i_adc_data  <= qv[15:0];

        @(posedge i_clk);
        i_adc_valid <= 1'b0;
        i_adc_data  <= 16'sd0;

        samp_idx = samp_idx + 1;
    end
    endtask

    always @(posedge i_clk) begin
        if (o_rms_win_done) begin
            rms_win_done_cnt <= rms_win_done_cnt + 1;
        end

        if (o_dbg_rms_sum_valid) begin
            rms_sum_valid_cnt <= rms_sum_valid_cnt + 1;
        end

        if (o_dbg_rms_mean_valid) begin
            rms_mean_valid_cnt <= rms_mean_valid_cnt + 1;
        end

        if (o_rms_valid) begin
            rms_valid_cnt <= rms_valid_cnt + 1;
        end
    end

    always @(posedge i_clk) begin
        if (i_adc_valid) begin
            adc_evt_cnt <= adc_evt_cnt + 1;
        end

        if (o_fir_valid) begin
            fir_evt_cnt <= fir_evt_cnt + 1;
            $fdisplay(f_fir, "%0d", o_fir_data);
        end

        if (o_cic_valid) begin
            cic_evt_cnt <= cic_evt_cnt + 1;
            $fdisplay(f_cic, "%0d", o_cic_data);
        end

        if (o_rms_valid) begin
            rms_evt_cnt <= rms_evt_cnt + 1;
            $fdisplay(f_rms, "%0d", o_rms_data);
            $display("[%0t] RMS valid: data=%0d, win_len=%0d, sample_idx=%0d",
                     $time, o_rms_data, o_dbg_rms_win_len, o_dbg_rms_sample_idx);
        end

        if (o_dbg_rms_sum_valid) begin
            $display("[%0t] RMS sum valid: sum=%0d", $time, o_dbg_rms_sum);
        end

        if (o_dbg_rms_mean_valid) begin
            $display("[%0t] RMS mean valid: mean=%0d", $time, o_dbg_rms_mean);
        end
    end

endmodule