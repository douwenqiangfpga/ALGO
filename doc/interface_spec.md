# 接口规格说明

## 1. 接口设计原则
全链路统一采用流式接口风格：

- `i_clk`
- `i_rst_n`
- `i_valid`
- `i_data`
- `o_valid`
- `o_data`

统一约定：

> 当 `o_valid=1` 时，`o_data` 在同一个时钟拍有效且稳定。

## 2. 顶层主链路

`adc_if -> fir31_lp_sym -> cic_decimator_n4_r10 -> rms_core`

## 3. 顶层模块接口

### 3.1 输入接口
- `i_clk`
- `i_rst_n`
- `i_adc_valid`
- `i_adc_data[15:0]`
- `i_rms_win_sel`

### 3.2 输出接口
- `o_adc_valid`
- `o_adc_raw[15:0]`
- `o_fir_valid`
- `o_fir_data[23:0]`
- `o_cic_valid`
- `o_cic_data[23:0]`
- `o_rms_valid`
- `o_rms_data[31:0]`
- `o_rms_win_done`

### 3.3 RMS 窗口选择定义
- `i_rms_win_sel = 0`：窗口长度 2000 点
- `i_rms_win_sel = 1`：窗口长度 2400 点

## 4. 模块接口定义

### 4.1 adc_if
#### 输入
- `i_clk`
- `i_rst_n`
- `i_adc_valid`
- `i_adc_data[15:0]`

#### 输出
- `o_valid`
- `o_data[15:0]`

#### 说明
- 将 ADC 原始输入整理为内部统一流式接口
- 第一版主要做打拍与接口统一

### 4.2 fir31_lp_sym
#### 输入
- `i_clk`
- `i_rst_n`
- `i_valid`
- `i_data[15:0]`

#### 输出
- `o_valid`
- `o_data[23:0]`

#### 说明
- 31 tap 对称低通 FIR
- 仅在 `i_valid=1` 时接收新样点并更新计算

### 4.3 cic_decimator_n4_r10
#### 输入
- `i_clk`
- `i_rst_n`
- `i_valid`
- `i_data[23:0]`

#### 输出
- `o_valid`
- `o_data[23:0]`

#### 说明
- 4 级 CIC，10 倍抽取
- 每累计 10 个有效输入点输出 1 个有效点

### 4.4 rms_core
#### 输入
- `i_clk`
- `i_rst_n`
- `i_valid`
- `i_data[23:0]`
- `i_win_sel`

#### 输出
- `o_valid`
- `o_data[31:0]`
- `o_win_done`

#### 说明
- 对 CIC 输出做 RMS 有效值计算
- 支持 2000/2400 两档窗口
- 第一版定义 `o_valid` 与 `o_win_done` 同拍输出

## 5. 数据节拍关系

| 级别 | valid 名称 | 事件频率 | 数据说明 |
|---|---|---:|---|
| ADC 输入 | `i_adc_valid` | 1.2 MHz | 新 ADC 样点 |
| ADC 接口输出 | `o_adc_valid` | 1.2 MHz | 整理后的 ADC 数据 |
| FIR 输出 | `o_fir_valid` | 1.2 MHz | FIR 滤波输出 |
| CIC 输出 | `o_cic_valid` | 120 kHz | 抽 10 后输出 |
| RMS 输出 | `o_rms_valid` | 50/60 Hz | 每窗口 1 个结果 |
| RMS 窗口完成 | `o_rms_win_done` | 50/60 Hz | 窗口结束脉冲 |

## 6. 第一版暂不加入的接口
为降低系统复杂度，第一版暂不加入以下接口能力：

- `ready` 反压接口
- bypass 控制
- overflow 标志
- 总线寄存器接口
- 多通道输入接口
