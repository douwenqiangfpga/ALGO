# 固定点位宽规划

## 1. 规划原则
第一版位宽规划以“先保证不溢出、后再优化资源”为原则：

- 整条 FIR/CIC 链路按 signed 定点处理
- RMS 平方与累加按 unsigned 处理
- 第一版位宽偏保守，便于快速打通链路

## 2. 位宽总表

| 模块 | 信号 | 位宽 | 类型 |
|---|---|---:|---|
| ADC | `adc_data` | 16 | signed |
| FIR | `coef` | 18 | signed |
| FIR | 乘法结果 | 34 | signed |
| FIR | 累加器 | 40 | signed |
| FIR | 输出 | 24 | signed |
| CIC | 输入 | 24 | signed |
| CIC | 内部级联 | 40 | signed |
| CIC | 输出 | 24 | signed |
| RMS | 输入 | 24 | signed |
| RMS | 平方结果 | 48 | unsigned |
| RMS | 累加器 | 64 | unsigned |
| RMS | 均值 | 48 | unsigned |
| RMS | 开方输出 | 24 | unsigned |
| RMS | 对外输出 | 32 | unsigned |

## 3. FIR 位宽说明

### 3.1 输入与系数
- FIR 输入位宽：16 bit signed
- FIR 系数位宽：18 bit signed

### 3.2 乘法与累加
- 单次乘法结果位宽：16 + 18 = 34 bit
- 31 tap 累加理论增益需要额外约 5 bit
- FIR 内部累加器建议使用 40 bit signed

### 3.3 FIR 输出
- 第一版 FIR 输出统一裁剪为 24 bit signed
- 裁剪方式由 `round_sat.v` 统一处理

## 4. CIC 位宽说明

### 4.1 参数
- N = 4
- R = 10
- M = 1

### 4.2 位宽增长
CIC 理论位宽增长：

`B_growth = N * log2(R*M)`

代入本设计参数后约为 13.3 bit，工程上按 14 bit 处理。

### 4.3 内部与输出
- CIC 输入位宽：24 bit signed
- CIC 内部位宽：40 bit signed
- CIC 输出位宽：24 bit signed

## 5. RMS 位宽说明

### 5.1 输入
- RMS 输入来自 CIC 输出
- 输入位宽：24 bit signed

### 5.2 平方与累加
- 24 bit signed 平方后，结果按 48 bit unsigned 处理
- 窗口累加器统一采用 64 bit unsigned
- 该位宽同时覆盖 2000 点 / 2400 点窗口

### 5.3 均值与开方
- 均值结果保留 48 bit unsigned
- 开方输出保留 24 bit unsigned
- 对外输出扩展为 32 bit unsigned，便于后续接口处理

## 6. 后续优化方向
第一版链路跑通后，可再考虑：

- 缩减 FIR/CIC 内部位宽
- 优化 RMS 除法实现
- 评估舍入与截位误差
- 根据资源使用情况调整输出位宽
