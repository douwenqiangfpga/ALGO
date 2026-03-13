clc; clear; close all;

%% =========================================================
%  check_fir_cic_rms_result.m
% ==========================================================

%% ------------------------------
% 基本参数
% -------------------------------
fs_adc   = 1.2e6;
R        = 10;
amp      = 12000;
adc_bits = 16;

n1 = 30000;   % 60Hz 段
n2 = 30000;   % 50Hz 段

% FIR / CIC 固定点参数
FIR_SHIFT_R = 17;   % FIR 系数 Q1.17 还原
CIC_SHIFT_R = 8;   % 这里改成 RTL 真实值，比如 13 或 14

%% ------------------------------
% 读取 RTL 输出
% -------------------------------
rtl_fir_file = fullfile('..', 'sim', 'out', 'fir_out_rtl.txt');
rtl_cic_file = fullfile('..', 'sim', 'out', 'cic_out_rtl.txt');
rtl_rms_file = fullfile('..', 'sim', 'out', 'rms_out_rtl.txt');

assert(exist(rtl_fir_file, 'file') == 2, '找不到文件: %s', rtl_fir_file);
assert(exist(rtl_cic_file, 'file') == 2, '找不到文件: %s', rtl_cic_file);

rtl_fir = readmatrix(rtl_fir_file); rtl_fir = rtl_fir(:);
rtl_cic = readmatrix(rtl_cic_file); rtl_cic = rtl_cic(:);

if exist(rtl_rms_file, 'file') == 2
    rtl_rms = readmatrix(rtl_rms_file);
    rtl_rms = rtl_rms(:);
else
    rtl_rms = [];
end

%% ------------------------------
% 生成与 TB 一致的输入
% 注意：第二段 50Hz 继续沿用全局 samp_idx，不重新从0开始
% -------------------------------
Nall = n1 + n2;
adc_in = zeros(Nall,1);

for k = 1:Nall
    n = k - 1;   % 全局连续采样计数
    if k <= n1
        f0 = 60;
    else
        f0 = 50;
    end
    adc_in(k) = round(amp * sin(2*pi*f0*n/fs_adc));
end
adc_in = sat_signed(adc_in, adc_bits);

%% ------------------------------
% 读取 FIR 系数（Q1.17）
% -------------------------------
coef_file = fullfile('..', 'data', 'fir', 'fir31ord_coeff_q17.txt');
assert(exist(coef_file, 'file') == 2, '找不到 FIR 系数文件: %s', coef_file);

coef_q17 = readmatrix(coef_file);
coef_q17 = coef_q17(:);
assert(numel(coef_q17) == 32, '31阶 FIR 应为 32 个系数，当前为 %d', numel(coef_q17));

%% ------------------------------
% MATLAB FIR 参考（按 RTL 定点口径）
% 31阶 -> 32 taps -> 16对对称抽头
% -------------------------------
x = double(adc_in(:));
h_q17 = double(coef_q17(:));

TAPS = 32;
fir_ref = zeros(size(x));
sr = zeros(TAPS,1);

for n = 1:length(x)
    sr(2:end) = sr(1:end-1);
    sr(1) = x(n);

    acc = 0;
    for k = 1:16
        pair_sum = sr(k) + sr(TAPS-k+1);
        acc = acc + pair_sum * h_q17(k);
    end

    y = round(acc / 2^FIR_SHIFT_R);
    fir_ref(n) = sat_signed(y, 24);
end
fir_ref = fir_ref(:);

%% ------------------------------
% FIR 偏移扫描
% -------------------------------
best_shift_fir = 0;
best_mae_fir   = inf;

fprintf('\nFIR 偏移扫描结果：\n');
for s = 0:20
    Ls = min(numel(rtl_fir) - s, numel(fir_ref));
    if Ls > 100
        err_tmp = double(rtl_fir(1+s:Ls+s)) - double(fir_ref(1:Ls));
        mae_tmp = mean(abs(err_tmp));
        fprintf('shift=%2d : mae=%g\n', s, mae_tmp);

        if mae_tmp < best_mae_fir
            best_mae_fir   = mae_tmp;
            best_shift_fir = s;
        end
    end
end

fprintf('best_shift_fir = %d, best_mae_fir = %g\n', best_shift_fir, best_mae_fir);

L_fir = min(numel(rtl_fir) - best_shift_fir, numel(fir_ref));
rtl_fir_aligned = double(rtl_fir(1+best_shift_fir : L_fir+best_shift_fir));
fir_ref_aligned = double(fir_ref(1:L_fir));
fir_err = rtl_fir_aligned - fir_ref_aligned;

fprintf('rtl_fir_aligned min/max = [%d, %d]\n', min(rtl_fir_aligned), max(rtl_fir_aligned));
fprintf('fir_ref_aligned min/max = [%d, %d]\n', min(fir_ref_aligned), max(fir_ref_aligned));

%% ------------------------------
% MATLAB CIC 参考
% 注意：用 FIR 对齐后的 RTL 输出作为 CIC 输入，隔离验证 CIC
% -------------------------------
cic_in = rtl_fir_aligned;

int1 = cumsum(cic_in);
int2 = cumsum(int1);
int3 = cumsum(int2);
int4 = cumsum(int3);

best_phase = -1;
best_mae_phase = inf;
best_cic_phase = [];

fprintf('\nCIC phase 扫描结果：\n');
for phase = 1:10
    decim_tmp = int4(phase:10:end);

    cmb1 = comb_stage(decim_tmp, 1);
    cmb2 = comb_stage(cmb1, 1);
    cmb3 = comb_stage(cmb2, 1);
    cmb4 = comb_stage(cmb3, 1);

    cic_tmp = round(cmb4 / 2^CIC_SHIFT_R);
    cic_tmp = sat_signed(cic_tmp, 24);

    L_tmp = min(numel(rtl_cic), numel(cic_tmp));
    if L_tmp > 100
        err_tmp = double(rtl_cic(51:L_tmp)) - double(cic_tmp(51:L_tmp));
        mae_tmp = mean(abs(err_tmp));
    else
        mae_tmp = inf;
    end

    fprintf('phase=%d, mae=%g\n', phase, mae_tmp);

    if mae_tmp < best_mae_phase
        best_mae_phase = mae_tmp;
        best_phase     = phase;
        best_cic_phase = cic_tmp;
    end
end

fprintf('best_phase = %d, best_mae_phase = %g\n', best_phase, best_mae_phase);

cic_ref = best_cic_phase;

fprintf('RTL CIC min/max = [%d, %d]\n', min(rtl_cic), max(rtl_cic));
fprintf('MATLAB CIC min/max = [%d, %d]\n', min(cic_ref), max(cic_ref));

%% ------------------------------
% CIC 偏移扫描
% -------------------------------
best_shift_cic = 0;
best_mae_cic   = inf;

fprintf('\nCIC 偏移扫描结果：\n');
for s = 0:20
    Ls = min(numel(rtl_cic) - s, numel(cic_ref));
    if Ls > 100
        err_tmp = double(rtl_cic(1+s:Ls+s)) - double(cic_ref(1:Ls));
        mae_tmp = mean(abs(err_tmp));
        fprintf('shift=%2d : mae=%g\n', s, mae_tmp);

        if mae_tmp < best_mae_cic
            best_mae_cic   = mae_tmp;
            best_shift_cic = s;
        end
    end
end

fprintf('best_shift_cic = %d, best_mae_cic = %g\n', best_shift_cic, best_mae_cic);

L_cic = min(numel(rtl_cic) - best_shift_cic, numel(cic_ref));
rtl_cic_aligned = double(rtl_cic(1+best_shift_cic : L_cic+best_shift_cic));
cic_ref_aligned = double(cic_ref(1:L_cic));
cic_err = rtl_cic_aligned - cic_ref_aligned;

%% ------------------------------
% RMS 参考（先保留，只有当 rtl_rms 非空时再算）
% 这里先按原逻辑
% -------------------------------
rms_err = [];
if ~isempty(rtl_rms)
    cic_ref_60 = cic_ref_aligned(1:floor(n1/R));
    cic_ref_50 = cic_ref_aligned(floor(n1/R)+1 : min(numel(cic_ref_aligned), floor((n1+n2)/R)));

    rms_ref_60 = calc_rms_by_window(cic_ref_60, 2000);
    rms_ref_50 = calc_rms_by_window(cic_ref_50, 2400);
    rms_ref = [rms_ref_60; rms_ref_50];

    L_rms = min(numel(rtl_rms), numel(rms_ref));
    if L_rms > 0
        rms_err = double(rtl_rms(1:L_rms)) - double(rms_ref(1:L_rms));
    end
else
    rms_ref = [];
end

rtl_rms = readmatrix('../sim/out/rms_out_rtl.txt');
rtl_rms = rtl_rms(:);

fprintf('rtl_rms length = %d\n', numel(rtl_rms));
disp('rtl_rms = ');
disp(rtl_rms.');

% 用当前已经对齐好的 cic_ref_aligned 来算参考
% cic_ref_60 = cic_ref_aligned(1:3000);
% cic_ref_50 = cic_ref_aligned(3001:6000);
% 
% rms_ref_60 = calc_rms_by_window(cic_ref_60, 2000);
% rms_ref_50 = calc_rms_by_window(cic_ref_50, 2400);

%% ------------------------------
% RMS 参考
% 按 FIR/CIC 对齐后的实际长度切分，不再写死 3000/6000
% ------------------------------

% 第一段（60Hz）在 FIR 对齐后还剩多少 ADC 点
n1_fir_aligned = n1 - best_shift_fir;

% 第一段经过 CIC decimation 后，理论还能得到多少点
% 对于 phase=best_phase 的 decimation：
% 取样位置为 phase, phase+R, phase+2R, ...
n1_cic_full = floor((n1_fir_aligned - best_phase) / R) + 1;
n1_cic_full = max(n1_cic_full, 0);

% 再考虑 CIC 偏移对齐，把前 best_shift_cic 个点裁掉
n1_cic_aligned = max(n1_cic_full - best_shift_cic, 0);

% 防止超过实际数组长度
n1_cic_aligned = min(n1_cic_aligned, numel(cic_ref_aligned));

% 按实际长度切分
cic_ref_60 = cic_ref_aligned(1:n1_cic_aligned);
cic_ref_50 = cic_ref_aligned(n1_cic_aligned+1:end);

fprintf('cic_ref_aligned length = %d\n', numel(cic_ref_aligned));
fprintf('cic_ref_60 length      = %d\n', numel(cic_ref_60));
fprintf('cic_ref_50 length      = %d\n', numel(cic_ref_50));

rms_ref_60 = calc_rms_by_window(cic_ref_60, 2000);
rms_ref_50 = calc_rms_by_window(cic_ref_50, 2400);

rms_ref = [rms_ref_60; rms_ref_50];

fprintf('rms_ref length = %d\n', numel(rms_ref));
disp('rms_ref = ');
disp(rms_ref.');

fprintf('\n第二个 RMS 点窗口起点扫描：\n');
for offset = 0:30
    if (2400 + offset) <= numel(cic_ref_50)
        seg = cic_ref_50(1+offset : 2400+offset);
        rms_tmp = floor(sqrt(floor(sum(double(seg).^2) / 2400)));
        fprintf('offset=%2d, rms=%d, err=%d\n', offset, rms_tmp, abs(rms_tmp - rtl_rms(2)));
    end
end

%% 验证第二个 RMS 是否为“混合窗口”
n_remain_60 = numel(cic_ref_60) - 2000;   % 第一段做完一个2000点窗口后剩余点数
n_need_50   = 2400 - n_remain_60;         % 第二个窗口还需要多少个50Hz点

fprintf('\n混合窗口信息：\n');
fprintf('n_remain_60 = %d\n', n_remain_60);
fprintf('n_need_50   = %d\n', n_need_50);

mix_seg = [ ...
    cic_ref_60(end-n_remain_60+1:end); ...
    cic_ref_50(1:n_need_50) ...
];

rms_mix = floor(sqrt(floor(sum(double(mix_seg).^2) / 2400)));

fprintf('rms_mix = %d\n', rms_mix);
fprintf('rtl_rms(2) = %d\n', rtl_rms(2));
fprintf('mix_err = %d\n', abs(rms_mix - rtl_rms(2)));

%% ------------------------------
% 误差统计
% -------------------------------
fprintf('\n================ 误差统计 ================\n');
print_err_stat('FIR', fir_err);
print_err_stat('CIC', cic_err);

if ~isempty(rms_err)
    print_err_stat('RMS', rms_err);
else
    fprintf('RMS:\n');
    fprintf('  当前无有效 RMS 对比数据\n');
end

%% ------------------------------
% 画图
% -------------------------------
figure;
plot(rtl_fir_aligned); hold on;
plot(fir_ref_aligned);
grid on;
title(sprintf('FIR 输出对比（最佳偏移 = %d）', best_shift_fir));
legend('RTL', 'MATLAB');

figure;
plot(rtl_cic_aligned); hold on;
plot(cic_ref_aligned);
grid on;
title(sprintf('CIC 输出对比（phase=%d, shift=%d）', best_phase, best_shift_cic));
legend('RTL', 'MATLAB');

figure;
plot(rtl_cic_aligned - cic_ref_aligned);
grid on;
title('CIC 误差');

%% ------------------------------
% 保存对比结果
% -------------------------------
out_dir = fullfile('..', 'sim', 'out');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

writematrix([rtl_fir_aligned, fir_ref_aligned, fir_err], ...
    fullfile(out_dir, 'cmp_fir_rtl_matlab_err.txt'), 'Delimiter', 'tab');

writematrix([rtl_cic_aligned, cic_ref_aligned, cic_err], ...
    fullfile(out_dir, 'cmp_cic_rtl_matlab_err.txt'), 'Delimiter', 'tab');

if ~isempty(rms_err)
    writematrix([double(rtl_rms(1:length(rms_err))), double(rms_ref(1:length(rms_err))), rms_err], ...
        fullfile(out_dir, 'cmp_rms_rtl_matlab_err.txt'), 'Delimiter', 'tab');
end

fprintf('\n比较结果已保存到 sim/out/ 下。\n');

%% =========================================================
% 子函数
% ==========================================================
function y = sat_signed(x, bits)
    xmax = 2^(bits-1)-1;
    xmin = -2^(bits-1);
    y = x;
    y(y > xmax) = xmax;
    y(y < xmin) = xmin;
end

function y = comb_stage(x, M)
    y = zeros(size(x));
    for k = 1:length(x)
        if k <= M
            y(k) = x(k);
        else
            y(k) = x(k) - x(k-M);
        end
    end
end

function y = calc_rms_by_window(x, win_len)
    x = double(x(:));
    nwin = floor(length(x)/win_len);
    y = zeros(nwin, 1);
    for i = 1:nwin
        seg = x((i-1)*win_len + 1 : i*win_len);
        y(i) = floor(sqrt(floor(sum(seg.^2) / win_len)));
    end
end

function print_err_stat(name_str, err)
    fprintf('%s:\n', name_str);
    fprintf('  max abs err  = %g\n', max(abs(err)));
    fprintf('  mean abs err = %g\n', mean(abs(err)));
    fprintf('  rms err      = %g\n', sqrt(mean(err.^2)));
end