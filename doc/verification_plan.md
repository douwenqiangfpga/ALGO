# 验证计划

## 1. 验证目标

本工程验证目标为：

- 验证 FIR31 阶低通滤波器功能正确，输出幅值、延时和定点缩放口径与 MATLAB 参考一致。
- 验证 CIC 4 级抽 10 结构功能正确，抽取节拍、输出幅值和 MATLAB 参考一致。
- 验证 RMS 窗口统计功能正确，窗口结束、平方和、均值与最终 RMS 输出时序正确。
- 验证整条 `ADC -> FIR -> CIC -> RMS` 数据链在顶层联调下可稳定工作。

## 2. 已完成验证结论

### 2.1 FIR 结论

- FIR 系数采用 Q1.17 定点格式。
- FIR 输出前必须使用 `SHIFT_R = 17` 做定点还原。
- FIR RTL 与 MATLAB 对比后，存在 **1 拍固定偏移**。
- 对齐该 1 拍后，FIR 误差已降到很小范围，可认为功能正确。

### 2.2 CIC 结论

- CIC 采用 `N=4, R=10, M=1`。
- MATLAB 参考需要采用与 RTL 一致的输出缩放口径。
- CIC 参考对比时，使用 **FIR 对齐后的 RTL 输出** 作为输入，可以隔离 FIR 误差对 CIC 验证的影响。
- CIC 存在固定 phase 与固定输出偏移；完成对齐后，误差处于可接受范围，主体功能正确。

### 2.3 RMS 结论

- `rms_window_ctrl`、`square_accum`、`rms_core` 时序链已跑通。
- 当前 RTL 行为为：
  - RMS 窗口 **连续运行**。
  - `i_win_sel` 切换时，**不会清零当前窗口计数和累加器**。
  - 因此窗口切换边界处，可能出现 **混合窗口 RMS**。
- 当前顶层仿真中，第二个 RMS 点已验证为：
  - 前段 60Hz 剩余 `997` 点
  - 后段 50Hz 前 `1403` 点
  - 共 `2400` 点构成的混合窗口结果。
- 该混合窗口参考值与 RTL 输出误差很小，可认为 RTL 行为已经被正确解释。

## 3. 顶层验证策略

### 3.1 输入激励

当前顶层 testbench 使用两段连续激励：

- 第一段：60 Hz 正弦，30000 个 ADC 样点
- 第二段：50 Hz 正弦，30000 个 ADC 样点

注意：

- 第二段输入继续沿用全局 `samp_idx`
- 切频时不重置相位
- MATLAB 参考模型必须保持相同输入口径

### 3.2 顶层输出文件

顶层 testbench 将以下 RTL 输出写入文本：

- `sim/out/fir_out_rtl.txt`
- `sim/out/cic_out_rtl.txt`
- `sim/out/rms_out_rtl.txt`

### 3.3 关键调试信号

顶层需观测以下信号：

- FIR: `o_fir_valid`, `o_fir_data`
- CIC: `o_cic_valid`, `o_cic_data`
- CIC 调试：`o_dbg_cic_decim_cnt`, `o_dbg_cic_decim_valid`, `o_dbg_cic_decim_data`
- RMS: `o_rms_valid`, `o_rms_data`, `o_rms_win_done`
- RMS 调试：
  - `o_dbg_rms_sample_idx`
  - `o_dbg_rms_win_len`
  - `o_dbg_rms_sum_valid`
  - `o_dbg_rms_sum`
  - `o_dbg_rms_mean_valid`
  - `o_dbg_rms_mean`

## 4. MATLAB 校核口径

### 4.1 FIR 校核

- 使用定点乘加模型，不再使用单纯浮点 `filter` 结果直接代替 RTL 参考。
- FIR 误差统计前，先进行偏移扫描。
- 当前最佳对齐结果为：`best_shift_fir = 1`。

### 4.2 CIC 校核

- CIC 输入采用 **FIR 对齐后的 RTL 输出**。
- 先做 phase 扫描，再做 shift 扫描。
- 当前验证结论表明：CIC 主体正确，剩余误差主要来自边界和对齐细节。

### 4.3 RMS 校核

- RMS 参考应采用与 RTL 一致的 **连续窗口策略**。
- 在窗口长度切换时，不应默认重新从新段起点独立开窗。
- 对于当前验证用例，第二个 RMS 点应按混合窗口方式计算，而非纯 50Hz 2400 点窗口。

## 5. 后续建议

后续如需进一步优化，可按以下顺序推进：

1. 将 MATLAB 校核脚本整理为最终版，固定 FIR/CIC/RMS 对齐口径。
2. 在文档中明确 RMS 连续窗口策略，避免误将混合窗口当作错误。
3. 若产品需求要求“切换窗口长度时重新开窗”，再修改 RTL 行为，而不是修改当前验证口径。
