# FIR+CIC+RMS 工程最终版设计说明

## 1. 文档目的

本文档用于对当前版本 `fir_cic_rms_project` 工程的实现方案、模块划分、关键参数、数据时序、验证结果和当前设计口径进行统一说明。

本文档对应的是当前已经完成单模块仿真与顶层联调验证的版本，适合作为：

- 当前工程设计说明
- 评审前的实现口径说明
- 后续优化与扩展的基线版本说明

---

## 2. 工程目标

本工程用于对 ADC 采样数据进行数字处理，完成以下功能链路：

ADC 输入 → FIR 低通滤波 → CIC 抽取 → RMS 有效值计算 → 输出结果

当前版本设计目标为：

- ADC 输入采样率：1.2 MHz
- FIR：31 阶低通 FIR（32 taps）
- CIC：4 级，抽取 10 倍，M=1
- RMS 输入：取 CIC 输出
- RMS 窗口长度：支持 2000 / 2400 两档
- 输出速率：CIC 输出 120 kHz，RMS 输出按窗口结束事件产生

---

## 3. 总体架构

当前顶层主链路如下：

ADC 输入  
→ `fir31_lp_sym`  
→ `cic_decimator_n4_r10`  
→ `rms_core`  
→ 输出 / 调试信号

顶层模块：

- `fir_cic_rms_top.v`

核心子模块：

- FIR：`fir31_lp_sym.v`
- FIR 系数 ROM：`fir31_coeff_rom.v`
- CIC：`cic_decimator_n4_r10.v`
- RMS：`rms_core.v`
- RMS 窗口控制：`rms_window_ctrl.v`
- RMS 平方和累加：`square_accum.v`
- 开方模块：`sqrt_uint.v`

公共基础模块：

- `round_sat.v`
- `valid_pipe.v`
- `delay_line.v`

---

## 4. 关键参数

### 4.1 输入输出参数

- ADC 输入位宽：16 bit signed
- ADC 有效采样速率：1.2 MHz
- FIR 输出位宽：24 bit signed
- CIC 输出位宽：24 bit signed
- RMS 输出位宽：32 bit unsigned（高位零扩展）

### 4.2 FIR 参数

- FIR 类型：低通对称 FIR
- FIR 阶数：31 阶
- 抽头数：32 taps
- 系数量化格式：Q1.17，18 bit signed
- FIR 输出缩放：`SHIFT_R = 17`

### 4.3 CIC 参数

- 级数 N：4
- 抽取率 R：10
- 微分延时 M：1
- CIC 输出缩放：按当前 RTL 参数实现

### 4.4 RMS 参数

- RMS 输入：CIC 输出
- RMS 窗口模式：
  - `i_win_sel = 0` → 2000 点
  - `i_win_sel = 1` → 2400 点

---

## 5. 数据位宽规划

当前版本位宽规划如下：

| 位置          | 位宽 | 类型          |
| ------------- | ---: | ------------- |
| ADC 输入      |   16 | signed        |
| FIR 系数      |   18 | signed(Q1.17) |
| FIR 累加内部  |   40 | signed        |
| FIR 输出      |   24 | signed        |
| CIC 输入      |   24 | signed        |
| CIC 级联内部  |   40 | signed        |
| CIC 输出      |   24 | signed        |
| RMS 输入      |   24 | signed        |
| 平方结果      |   48 | unsigned      |
| 平方和累加    |   64 | unsigned      |
| 均值寄存      |   64 | unsigned      |
| 开方输出      |   32 | unsigned      |
| 顶层 RMS 输出 |   32 | unsigned      |

---

## 6. 时序与 valid 口径

当前工程统一采用：

- 单时钟域
- 数据有效由 `valid` 信号驱动
- 所有模块均按 `i_valid / o_valid` 口径工作

### 6.1 FIR

- `i_valid=1` 时输入新样点
- `o_valid` 与 FIR 输出对齐
- 当前经验证，FIR 相对 MATLAB 参考存在固定 1 拍偏移

### 6.2 CIC

- 仅在 `i_valid=1` 时推进积分器
- 每 10 个有效输入样点输出 1 个有效 `o_valid`
- 与 MATLAB 对比时，当前最佳抽取相位为 `phase = 1`
- 与 MATLAB 对比时，当前最佳输出偏移为 `shift = 3`

### 6.3 RMS

- 仅在 `i_valid=1` 时计数/累加
- `o_win_done` 表示窗口完成
- `o_dbg_sum_valid` 表示平方和输出有效
- `o_dbg_mean_valid` 表示均值输出有效
- `o_valid` 表示最终 RMS 输出有效
- 经修正后，当前每个窗口只输出 1 个 RMS valid 脉冲

---

## 7. FIR 设计说明

### 7.1 当前实现方式

`fir31_lp_sym.v` 采用偶数抽头对称 FIR 结构：

- 32 taps
- 16 对对称样点求和
- 16 个系数参与乘法
- 累加结果通过 `round_sat` 右移 17 位后输出

### 7.2 当前验证结论

MATLAB 对比结果表明：

- FIR 主体实现正确
- 系数口径正确
- 输出缩放口径正确
- 与 MATLAB 参考最佳对齐偏移为 `1`

当前已验证：

- `best_shift_fir = 1`
- `max abs err = 1`
- `mean abs err ≈ 0.495`
- `rms err ≈ 0.703`

因此当前版本可认为 FIR 已对齐通过。

---

## 8. CIC 设计说明

### 8.1 当前实现方式

`cic_decimator_n4_r10.v` 实现如下：

- 4 级 integrator
- 抽取 10 倍
- 4 级 comb
- 输出经 `round_sat` 缩放后裁到 24 bit

### 8.2 当前验证结论

MATLAB 对比时，为了隔离 FIR 误差，采用：

- 先将 FIR 输出按最佳偏移对齐
- 再用对齐后的 RTL FIR 输出作为 MATLAB CIC 输入
- 再进行 phase 扫描与 shift 扫描

当前验证结果：

- `best_phase = 1`
- `best_shift_cic = 3`
- `RTL CIC min/max = [-468711, 468711]`
- `MATLAB CIC min/max` 与 RTL 接近
- `mean abs err ≈ 934`
- `rms err ≈ 2004`

说明当前 CIC 主体结构正确，剩余误差主要来自：

- 前段边界条件
- 对齐偏移
- 定点细节差异

当前版本可认为 CIC 已基本对齐通过。

---

## 9. RMS 设计说明

### 9.1 当前实现结构

RMS 处理链如下：

- `rms_window_ctrl`：窗口计数与窗口结束标志
- `square_accum`：平方和累加
- `mean_reg`：窗口均值
- `sqrt_uint`：无符号整数开方
- `rms_core`：结果组织输出

### 9.2 当前关键修正

在开发过程中，RMS 曾出现以下问题：

- `o_win_done` 正常，但 `o_sum_valid` 不输出
- `o_valid` 输出次数翻倍

最终确认并修正为：

1. `square_accum.v` 必须兼容：
   - `i_win_done` 与最后一个 `i_valid` 同拍
   - `i_win_done` 晚一拍到来

2. `rms_core.v` 中：
   - 只允许一个时序块驱动 `o_valid/o_data`
   - 去掉重复触发的 `sqrt_start` 风格
   - 采用 `sum_valid` 延迟一拍输出最终 RMS

### 9.3 当前窗口行为口径

**当前版本 RMS 采用连续窗口模式。**

即：

- `i_win_sel` 切换时
- 不会清零当前窗口计数
- 不会清零当前平方和累加
- 当前未完成窗口将继续累计，直到满足新的窗口长度后输出

这意味着：

- 切换边界处的 RMS 结果，可能是混合窗口结果
- 第二段窗口不一定是纯后段信号的独立窗口

### 9.4 当前验证结论

RTL 顶层统计结果：

- `rms_win_done_cnt   = 2`
- `rms_sum_valid_cnt  = 2`
- `rms_mean_valid_cnt = 2`
- `rms_valid_cnt      = 2`

说明 RMS 主链时序已完全打通。

进一步校核表明：

- 第一个 RMS 点与 MATLAB 参考 60 Hz 窗口结果一致或误差可忽略
- 第二个 RMS 点不是纯 50 Hz 的 2400 点窗口结果
- 第二个 RMS 点与“混合窗口参考”高度一致

当前得到：

- `rtl_rms = [331447, 341964]`
- `rms_ref(纯分段) = [331447, 330438]`
- 混合窗口参考：`rms_mix = 342229`
- `mix_err = 265`

因此可以确认：

> 当前 RTL 第二个 RMS 点对应的是跨段连续窗口结果，而不是纯 50 Hz 独立窗口结果。

---

## 10. 当前验证结论总结

### 10.1 FIR

- 已通过
- 最佳对齐偏移：1
- 误差极小

### 10.2 CIC

- 已通过主体验证
- 最佳 phase：1
- 最佳 shift：3
- 误差可接受

### 10.3 RMS

- 主链时序已打通
- 输出次数正确
- 当前行为为连续窗口模式
- 第二个结果为混合窗口结果，已被 MATLAB 参考解释

---

## 11. 当前版本设计口径

当前版本正式采用以下口径：

1. FIR 输出采用 `SHIFT_R = 17` 进行 Q1.17 定点还原
2. CIC 验证按当前 RTL phase / shift 最佳匹配进行校核
3. RMS 采用连续窗口策略
4. `i_win_sel` 切换不会强制重起窗口
5. 切换边界处的 RMS 输出允许出现混合窗口结果

---

## 12. 后续建议

### 12.1 当前版本建议

当前版本建议保持 RTL 行为不变，作为基线版本。

### 12.2 后续可选优化方向

后续如有需求，可继续扩展为：

- 切换 `i_win_sel` 时强制重新起窗
- 增加 RMS 模式选择：
  - 连续窗口模式
  - 切换重起窗模式
- 多通道版本扩展
- 寄存器可配置版本
- 接口打包与系统集成版本

---

## 13. 结论

截至当前版本：

- FIR、CIC、RMS 三段功能链均已完成单模块验证与顶层联调验证
- 顶层仿真可正常运行
- MATLAB 校核链已建立
- 当前版本行为已能被完整解释
- 工程已具备进入“收口整理 / 评审材料整理 / 功能扩展”的条件



## 11. 当前版本限制

- RMS 窗口切换时不重新起窗，因此切换边界处可能出现混合窗口结果。
- MATLAB 校核依赖对齐参数 `best_shift_fir`、`best_phase`、`best_shift_cic`。
- 当前版本以单通道实现与验证为主，多通道扩展未纳入本版验证范围。
