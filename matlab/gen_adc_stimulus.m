clc; clear; close all;

%% 参数
fs_adc = 1.2e6;     % ADC采样率
amp    = 12000;     % 幅值
bits   = 16;        % ADC位宽

n1 = 30000;         % 60Hz段样点数
n2 = 30000;         % 50Hz段样点数

%% 生成输入
adc_in_60 = gen_sine_input(n1, 60, fs_adc, amp, bits);
adc_in_50 = gen_sine_input(n2, 50, fs_adc, amp, bits);

adc_in = [adc_in_60; adc_in_50];

%% 保存
out_dir = fullfile('..', 'data', 'stim');
if ~exist(out_dir, 'dir')
    mkdir(out_dir);
end

writematrix(adc_in, fullfile(out_dir, 'adc_in_ref.txt'), 'Delimiter', 'tab');

fprintf('已生成激励文件: %s\n', fullfile(out_dir, 'adc_in_ref.txt'));

%% 画图
figure;
plot(adc_in(1:3000));
grid on;
title('ADC 输入激励（前 3000 点）');
xlabel('样点');
ylabel('幅值');

%% 子函数
function x = gen_sine_input(N, f0, fs, amp, bits)
    n = (0:N-1).';
    x = round(amp * sin(2*pi*f0*n/fs));
    xmax = 2^(bits-1)-1;
    xmin = -2^(bits-1);
    x(x > xmax) = xmax;
    x(x < xmin) = xmin;
end