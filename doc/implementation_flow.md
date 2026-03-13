# 实现流程说明

## 1. 总体实现顺序
本工程采用“先参数与模型，后 RTL；先单模块，后系统集成”的实现策略。

推荐开发顺序如下：

1. 系统参数与处理链定义
2. 位宽规划
3. 接口规格定义
4. 模块实现顺序确定
5. 顶层时序与数据节拍规则定义
6. 公共基础模块开发
7. FIR 模块开发与验证
8. CIC 模块开发与验证
9. FIR + CIC 串接验证
10. RMS 模块开发与验证
11. 顶层联调
12. 后续控制与扩展功能补充

## 2. 已确认的系统口径

### 2.1 主处理链
`ADC输入 → FIR31低通 → CIC抽10 → RMS有效值计算 → 输出`

### 2.2 核心参数
- ADC 输入位宽：16 bit
- FIR：31 tap
- CIC：N=4, R=10, M=1
- RMS 输入取 CIC 输出
- RMS 固定窗口预留两档：2000 / 2400

## 3. 模块实现顺序

### 3.1 第一阶段：公共基础模块
先实现：
- `round_sat.v`
- `valid_pipe.v`
- `delay_line.v`

目标：
- 为 FIR/CIC/RMS 提供统一基础组件

### 3.2 第二阶段：FIR 模块
实现：
- `fir31_lp_sym.v`
- `tb_fir31_lp_sym.sv`

目标：
- 先打通 16 bit 输入到 24 bit 输出的 FIR 链路
- 验证 valid 与数据对齐

### 3.3 第三阶段：CIC 模块
实现：
- `cic_integrator.v`
- `cic_comb.v`
- `cic_decimator_n4_r10.v`
- `tb_cic_decimator_n4_r10.sv`

目标：
- 实现 4 级 CIC 抽 10
- 验证 120 kHz 输出节拍

### 3.4 第四阶段：FIR + CIC 串接验证
目标：
- 在不引入 RMS 的情况下，先验证主滤波抽取链路

### 3.5 第五阶段：RMS 模块
实现：
- `rms_window_ctrl.v`
- `square_accum.v`
- `sqrt_uint.v`
- `rms_core.v`
- `tb_rms_core.sv`

目标：
- 支持 2000/2400 两档窗口
- 输出 RMS 结果与窗口完成脉冲

### 3.6 第六阶段：顶层联调
实现：
- `fir_cic_rms_top.v`
- `tb_fir_cic_rms_top.sv`

目标：
- 串接 ADC/FIR/CIC/RMS 整条链路
- 输出关键观测点

## 4. 顶层时序规则已定内容
- 全链路采用单时钟域 + valid 使能
- 所有 valid 定义为单拍脉冲
- 仅在 `valid=1` 时更新模块内部状态
- 所有模块统一遵守：`valid=1` 同拍 `data` 有效

## 5. 第一版暂缓内容
为了优先打通主链路，以下内容放到后续版本：

- 可配置寄存器与总线接口
- 多通道扩展
- bypass 与模式切换
- 更复杂的状态监控与异常标志
- 动态 FIR/CIC 参数配置
