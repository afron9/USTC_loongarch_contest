# 📘 Re-establishing Fetch-Directed Instruction Prefetching: An Industry Perspective

---

## 📌 摘要

本文聚焦于 FDP（Fetch Directed Prefetching），一种高效、低硬件开销的指令预取机制：

- 使用已有的分支预测器组件（如 direction predictor、BTB）；
- 提出两个核心改进：
  1. 更完善的分支历史管理；
  2. Fetch 后的路径修正；
- 相比传统 FDP，本文的 FDP 实现快 41%，硬件总开销仅 195 字节。

---

## I. Introduction

- 现代指令工作集大，I-cache 缺失严重；
- 顺序预取策略不适用于非线性指令流；
- FDP 基于预测路径预取，更前瞻；
- 提出了新的优化方法和实现路径，使 FDP 成为工业界可用的解决方案。

---

## II. Background

### A. Branch Prediction

- 使用方向预测器、BTB、RAS、Loop predictor；
- 保持 GHR（全局历史寄存器）一致性对分支准确性关键；
- 趋势：更大表、更深历史、更宽 BTB。

### B. Fetch-Directed Prefetch

- 通过解耦分支预测与取指逻辑，引入 FTQ（Fetch Target Queue）；
- FTQ 的地址被用于触发提前的指令预取；
- 相比传统 prefetch 更低误判率，适合工业处理器。

---

## III. Modern Frontend Trends

现代处理器前端发展方向：

- 多级 BTB（L0 + L1）；
- 高容量 GHR 和 prediction table；
- 多端口/分银行结构，有利于并发 prefetch；
- 这些趋势使 FDP 更容易集成。

---

## IV. FDP Microarchitecture

### ✳️ 结构组成：

- **FTQ**：接收预测地址；
- **PIQ (Prefetch Instruction Queue)**：记录预取候选；
- **Prefetch Buffer**：缓冲已经发起预取但尚未命中的 cache blocks。

### ✳️ 关键机制：

- **Filtering Heuristics**：按优先级和距离筛选有效预取；
- **Cache Probe Filtering**：预取前在 L1 探测命中则取消；
- **Eviction Tracking**：记录被驱逐 cache 行以便再次预取。

> ✅ 总额外硬件开销仅 195 字节

---

## V. FDP Improvements

### A. Branch History Management

- 对未被 BTB 命中的 not-taken 分支，仍更新分支历史；
- 增强预测器对真实执行路径的感知。

### B. Post-Fetch Correction

- 当发现路径错误时，允许“撤销+重导向”下一个预取路径；
- 提升在误预测下的预取效果。

---

## VI. Evaluation Methodology

- 使用 gem5 模拟器；
- 基于 Google DataCenter 的工作负载 trace；
- 评估指标包括：IPC、预取准确率、带宽、污染率等；
- 比较对象包括 baseline FDP、增强版 FDP 和其他主流预取器。

---

## VII. Evaluation Results

- **增强 FDP 性能提升 41%**，超过 IPC-1 大赛冠军；
- 与 EIP、Temporal Streaming、SHiFT 等方案对比，FDP 在：
  - 成本
  - 吞吐
  - 可部署性
  - 一致性方面更具优势；
- 即使只有 195 字节硬件资源，仍表现出色。

---

## VIII. Related Work

- **Temporal Streaming**：利用时间局部性预取；
- **SHiFT**：共享前端跟踪器；
- **Confluence**：统一不同线程的前端访问路径；
- 本文 FDP 提案强调工业实践与结构简洁性。

---

## IX. Conclusion

- FDP 是高度工业可行的预取架构；
- 在极低开销下大幅提高性能；
- 建议未来将 FDP 作为新的研究和商业前端设计的基线；
- 与现代前端技术（大预测表、多BTB层级）高度兼容。

---

📎 [DOI 链接](https://doi.org/10.48550/arXiv.2306.08364)
