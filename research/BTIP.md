# 📘 BTIP: Branch Triggered Instruction Prefetcher — 设计内容总结

## 1. 引言（Introduction）

- 大型软件系统引入大量 runtime 和库，导致指令工作集大幅增加，远超 I-cache 容量；
- 传统 Fetch-Directed Instruction Prefetching（FDIP）能降低部分 miss，但仍无法处理：
  - 分支预测错误带来的路径清空；
  - I-cache miss 预取时机过晚；
- 提出 BTIP 机制，利用分支作为触发点，提前预取未来将执行的关键指令块（dst-cachelines）；
- 采用增强型 BTB 存储预取元数据，降低硬件开销。

---

## 2. 背景（Background）

### 2.1 分支预测单元（Branch Prediction Unit, BPU）

- 使用 BTB、TAGE、ITTAGE 和 RAS 等组件构建预测路径；
- 分支类型包括直接分支、条件分支、间接分支和返回分支；
- 高性能分支预测器为 FDP/BTIP 提供精确控制路径预测。

### 2.2 FDIP 工作原理

- 前端架构解耦：BPU → Fetch Target Queue (FTQ) → Prefetch Engine；
- FDIP 会根据 FTQ 的内容提前加载 I-cache 行；
- 受限于：
  - FTQ 被分支误预测清空；
  - 部分 miss 的预取延迟太长，无法及时响应。

---

## 3. 动机（Motivation）

- 对 IPC-1 的 benchmark 分析表明：
  - FDIP 仍可优化约 14.8% 的前端瓶颈；
  - I-cache miss 的成因：47.5% 来自分支误预测，52.5% 来自预取过晚；
- PDIP 方案只解决了分支误预测带来的 miss，未覆盖“预取过晚”问题，且引入高存储开销；
- 激励设计 BTIP：能同时优化两类 miss，并重用已有 BTB 资源。

---

## 4. BTIP 设计（Design）

### 4.1 架构概述

- 引入 BTIP 预测单元，识别 **src-branch → dst-cachelines** 关系；
- 架构新增组件：
  - **TAGE Accuracy Table (TAT)**：评估分支预测准确性；
  - **BTIP Table**：存储间接分支的预取元数据；
  - **BTIP BTB**：增强版 BTB，扩展字段存放 metadata；
  - **Branch History Queue (BHQ)**：记录分支历史与执行时间；
  - **MSHR 扩展**：记录 miss 的发起与加载时间，评估延迟；
  - **Prediction Unit**：在预测时机触发预取。

### 4.2 构建预取元数据

- 分类：
  - **分支误预测**：
    - 若 miss 指令距离最近错误分支小于阈值（∆ID < ID_THRESH），则归因于误预测；
    - 记录其 src-branch 为该分支，dst 为 miss 的 cacheline；
  - **预取过晚**：
    - 若 ∆ID > 阈值，表示 FDIP 已发起预取但不够早；
    - 利用 BHQ 查找在 miss 发生前执行过的 src-branch；
    - 构建（src-branch, dst）关系，存入 BTIP Table/BTB。

### 4.3 触发预取逻辑

- BPU 生成分支预测 → 查询 BTIP Table 和 BTIP BTB；
- 若命中，判断该分支是否预测精度高：
  - 若高，则丢弃预取（避免污染）；
  - 否则提交至预取队列（PQ）；
- FDIP 优先，BTIP 只在有带宽空闲时使用。

### 4.4 BTB 修改设计

- 将原 BTB 划分为：
  - 常规 BTB（不变）；
  - BTIP BTB（添加 42 位 metadata）；
- 插入策略确保 PC 只在一个表命中；
- 替换策略：
  - 若 BTB 有命中项，则交换条目；
  - 否则直接在 BTIP BTB 插入。

### 4.5 优化技术

- **预测准确性过滤**：
  - 若预测器命中率高，不触发预取；
- **目标压缩编码**：
  - 以 offset 替代 full 地址；
  - 支持最多存储 7 个目标地址，编码模式占 2 bit；
  - 采用 4 种压缩模式（详见论文 Table 1）。

### 4.6 总体流程整合

- miss 发生 → 构建 metadata → 存入表；
- 分支预测发生 → 查表命中 → 判断准确率 → 决定是否发起预取。

### 4.7 存储开销

| 组件           | 大小       |
|----------------|------------|
| BHQ            | 1345 bytes |
| TAT            | 160 bytes  |
| MSHR 扩展      | 24 bytes   |
| BTIP Table     | 5888 bytes |
| BTIP BTB (2048)| 11,264 bytes |
| **合计**       | **18.24 KB** |

