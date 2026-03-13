clc; clear;

% =========================================================
% 31阶 FIR 系数生成
% fs = 1.2 MHz, 通带 = 0~20 kHz, 阻带起点 = 60 kHz
% Quantization: signed Q1.17 (18-bit)
% 注意：31阶 FIR = 32 taps
% =========================================================

fs      = 1.2e6;
fp      = 20e3;
fsb     = 60e3;
ord     = 31;          % 31阶
num_tap = ord + 1;     % 32 taps
q_bits  = 17;          % Q1.17
coef_w  = 18;

out_dir = fullfile('..','data','fir');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

use_firpm = exist('firpm','file') == 2;

if use_firpm
    f = [0 fp fsb fs/2] / (fs/2);
    a = [1 1 0 0];
    w = [1 8];
    h = firpm(ord, f, a, w);
else
    fc = 35e3;
    h = fir1(ord, fc/(fs/2), kaiser(num_tap, 6));
end

% 归一化 DC 增益到 1
h = h / sum(h);

% 量化到 Q1.17
scale = 2^q_bits;
h_q = round(h * scale);

% 饱和到 signed 18-bit 范围
qmax =  2^(coef_w-1)-1;
qmin = -2^(coef_w-1);
h_q(h_q > qmax) = qmax;
h_q(h_q < qmin) = qmin;

writematrix(h_q(:), fullfile(out_dir, 'fir31ord_coeff_q17.txt'), 'Delimiter', 'tab');

hex_lines = strings(num_tap,1);
for k = 1:num_tap
    v = h_q(k);
    if v < 0
        v_tc = 2^coef_w + v;
    else
        v_tc = v;
    end
    hex_lines(k) = string(upper(dec2hex(v_tc, ceil(coef_w/4))));
end
fid = fopen(fullfile(out_dir, 'fir31ord_coeff_q17_hex.txt'),'w');
for k = 1:num_tap
    fprintf(fid, '%s\n', hex_lines(k));
end
fclose(fid);

fid = fopen(fullfile(out_dir, 'fir31ord_coeff_case.txt'),'w');
for k = 1:num_tap
    fprintf(fid, '        5''d%-2d : coef = 18''sd%d;\n', k-1, h_q(k));
end
fclose(fid);

fprintf('Generated files:\n');
fprintf('  %s\n', fullfile(out_dir, 'fir31ord_coeff_q17.txt'));
fprintf('  %s\n', fullfile(out_dir, 'fir31ord_coeff_q17_hex.txt'));
fprintf('  %s\n', fullfile(out_dir, 'fir31ord_coeff_case.txt'));

fprintf('\nCoefficient summary (32 taps):\n');
disp(h_q(:).');
