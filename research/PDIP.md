# 📘 PDIP: Priority Directed Instruction Prefetching（设计总结）

PDIP 是一种与现代 FDIP 前端协同工作的预取器，它专注于弥补 FDIP 在处理“关键指令缺失（FEC）”方面的不足，在数据中心大指令工作集场景下显著提升性能。

---

## 1️⃣ Introduction

- 大型代码应用常因 I-Cache 容量限制产生前端瓶颈。
- FDIP 能隐藏大部分 miss，但仍存在“无法隐藏”的关键 miss。
- PDIP 仅针对这些 **Front-end Critical（FEC） misses** 发起预取。

---

## 2️⃣ Background

### 2.1 Decoupled Front-end 架构

- 使用 Fetch Target Queue（FTQ）实现解耦。
- IAG（指令地址生成器）输出地址填充 FTQ，前端按预测路径预取。

### 2.2 FEC 缓存替换机制（EMISSARY）

- 保留会导致前端停顿的指令（FEC 行）。
- 仅 3.125% 的 FEC 行会被保留至 L2，防止污染。

---

## 3️⃣ Why Another Prefetcher?

- EMISSARY + FDIP 提升性能，但仍与 FEC-Ideal 存在差距。
- EIP 在 FDIP 下效果有限，且与 EMISSARY 存在冲突。
- PDIP 设计补充 FDIP，**专注预取对性能最关键的 FEC 行**。

---

## 4️⃣ PDIP 架构与原理

### 📌 Prefetch 触发机制

- 对每个关键 miss（FEC 行），记录其“触发器指令”（如错误预测的分支）。
- 当下一次遇到触发器指令时，即发起对该 FEC 行的预取。

### 🧠 选取策略

- 仅选取 **高成本的 FEC 行**（曾导致后端阻塞）；
- 避免对所有 miss 都进行预取。

---

## 5️⃣ 设计优化

### 5.1 PDIP Table

- 表项结构包含多个目标地址（用 offset mask 压缩）；
- 使用 block 地址作为索引（不是精确 PC）。

### 5.2 缓解污染策略

- 仅插入造成后端阻塞的 FEC；
- 使用插入概率（如 25%）降低偶发污染。

### 5.3 硬件代价

- 默认配置：512 sets × 8-way，支持两个目标地址；
- 总硬件开销为 **43.5KB**，性价比高。

---

## 6️⃣ 实验方法

- 使用 gem5 模拟 Golden Cove 架构；
- 运行 16 个大指令多线程工作负载；
- 模拟 1 亿条指令，评估 IPC、准确率、预取覆盖率。

---

## 7️⃣ 实验结果

### ✅ 性能提升（Geomean IPC Speedup）

| 技术方案             | 平均 IPC 提升 |
|----------------------|----------------|
| EIP(46)              | 1.5%           |
| PDIP(44)             | 3.15%          |
| PDIP(44) + EMISSARY  | 3.7%           |

![性能对比图](#)

### 🎯 FEC Stalls 覆盖率

- PDIP 平均覆盖 FEC stall 的 67%，远超其他方法；
- 高压力 benchmark（如 verilator）中可减少超 50% 的 FEC stalls。

### 📈 预取准确率（Accuracy）

| 预取器       | PPKI | 准确率 |
|--------------|------|--------|
| EIP(46)       | 22   | 44%    |
| PDIP(44)      | 32   | 54%    |
| PDIP(11)      | 21   | 55%    |

### 🧪 表大小敏感性

- 最优表大小为 43.5KB，继续扩大带来收益递减；
- 在 verilator 等大基本块应用中建议增加 mask 位。

### ⚡ 能耗与面积

| 配置        | 能耗增加 | 面积增加 |
|-------------|-----------|-----------|
| PDIP(44)    | 0.62%     | 0.96%     |

### 🏗️ Prefetch Trigger 分布

- 平均 89% 的预取由 **分支预测错误**触发；
- 剩下 11% 来自上次的 taken branch。

---



## 🔚 结论

- PDIP 是一个专为 FDIP 架构设计的高效补充预取器；
- 专注性能关键 miss，准确率更高、污染更低；
- 在有限硬件预算下提供可观性能增益，与 EMISSARY 协同效果显著。



