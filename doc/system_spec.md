# 系统规格说明

## 1. 系统功能

本系统用于对 ADC 输入数据进行如下处理：

- 31 阶 FIR 低通滤波
- CIC 4 级 10 倍抽取
- RMS 有效值计算

处理主链为：

`ADC -> FIR -> CIC -> RMS`

## 2. 关键参数

- ADC 输入位宽：16 bit signed
- ADC 输入有效采样率：1.2 MHz
- FIR：31 阶（32 taps）
- FIR 系数格式：Q1.17
- FIR 输出位宽：24 bit signed
- CIC：N=4, R=10, M=1
- CIC 输出位宽：24 bit signed
- RMS 输入：CIC 输出
- RMS 输出位宽：32 bit unsigned
- RMS 窗口长度：2000 / 2400

## 3. 时序规则

- 系统采用单时钟域 + `valid` 使能方式。
- `i_adc_valid=1` 表示当前拍有一个新的 ADC 样点进入系统。
- FIR 每收到一个有效样点，输出一个有效 FIR 样点。
- CIC 每累计 10 个有效 FIR 输入，输出 1 个有效 CIC 样点。
- RMS 在窗口满时输出 1 个 RMS 结果。

## 4. RMS 行为说明

当前 RTL 定义下：

- RMS 窗口连续运行
- 切换 `i_win_sel` 时，不清零当前窗口计数与累加器
- 因此窗口切换边界可能出现混合窗口 RMS 结果

该行为已在仿真与 MATLAB 校核中得到验证。
