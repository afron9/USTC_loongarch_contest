
# 📚 Branch History Guided Instruction Prefetching（BHGP）总结

## 🎯 背景
现代处理器执行过程中，指令缓存（I-cache）缺失会严重影响取指速度，特别是在多发射流水线中尤为显著。为了提升取指效率，BHGP 提出了一种通过**分支历史指导的非顺序预取机制**。

---

## 🧠 核心思想

利用历史分支指令的信息，预测未来若干分支后可能导致 I-cache 缺失的“候选代码块”，从而提前预取这些代码块，减少等待延迟。

---

## ⚙️ 系统组件

| 组件 | 功能 |
|------|------|
| **BHQ（Branch History Queue）** | 保存最近执行的 `N` 个分支指令地址 |
| **PT（Prefetch Table）** | 记录每个触发分支及其关联的候选代码块地址和长度 |
| **BB** | 当前分支之后进入的候选块起始地址 |
| **L** | 候选块长度（以 cache lines 表示） |
| **M** | 是否发生过 I-cache miss（1 为发生） |

---

## 🚀 工作流程示意
[Br-1] ← 触发分支
 ↓ 
 [PT] 查询是否有 Br-1 记录 
 ↓ 
 如果有： → 预取候选块 BB-18 
 如果无： → 不预取

 
**更新逻辑**（若 BB-18 中发生 I-cache miss）：

- 将当前 BHQ 头（Br-1）与 BB-18、长度 L 更新进 PT；
- 下一次 Br-1 被执行时，即可提前发起对 BB-18 的预取。

---

## 📌 示例

- **序列**：Br-1 → Br-2 → Br-3 → Br-4 → Br-5 → **BB-18**（miss）
- **行为**：
  - BB-18 被记录为 Br-1 的候选块
  - 下次执行 Br-1 时，提前预取 BB-18

---

## 📈 性能提升

- I-cache miss 平均减少 **66%**
- 预取命中及时率超过 **80%**
- 比传统 NSP 和 mBTB 更精准、更高效

---

## 🖼 图示

![BHGP 流程图](./A_diagram_in_the_image_illustrates_the_process_of_.png)

---

## ✅ 优点

- 不依赖复杂的多分支预测器
- 硬件开销低，仅需记录 1 个候选块
- 适合执行 legacy 二进制代码

---

## 🛠️ 应用建议

适用于**高指令并发**处理器，如多发射、乱序执行架构，推荐与：
- 分支预测器结合使用
- 多级缓存体系协同优化


## questions 
>1. 设定了特定的N，这对预测有什么意义？
举个例子：第一次跳转时不会出现Cache Miss, 第二次也不会，直到第三次才出现miss，我就把要跳转的那个块和第一个跳转指令关联。这样相当于记录了一个时间序列：第一次、第二次、第三次，然而在预取时似乎又没有对于第二次、第三次跳转要同时满足的检测，所以这里的N到底有什么意义？为什么不可以直接把跳转的块和它前一个的分支指令关联？


# 📘 Fetch Directed Instruction Prefetching (FDP) 总结

## 1️⃣ 背景介绍

现代高性能处理器依赖于前端（instruction fetch engine）高效地为执行核心提供指令。**I-cache miss 会成为瓶颈**，导致处理器执行受阻。

为了缓解这一瓶颈，本文提出 **Fetch Directed Prefetching (FDP)**，一种基于预测路径、从前端中分离出的预取机制。

---

## 2️⃣ 什么是 Fetch Directed Instruction Prefetching?

**FDP（Fetch Directed Instruction Prefetching）** 是一种使用分支预测结果驱动指令预取的技术：

- 分支预测器产生 **fetch block 地址**
- 这些地址被存入 **Fetch Target Queue (FTQ)**
- FDP 使用这些地址提前进行预取，**即使 I-cache 发生 miss，预取仍能继续执行**

与传统“in-order/nextline”预取不同，FDP 基于预测路径，不依赖于顺序执行流，具有更强的前瞻性。

---

## 3️⃣ FDP 架构组成

### 核心组件

| 模块         | 描述 |
|--------------|------|
| **FTQ** (Fetch Target Queue) | 缓冲从分支预测器传来的 fetch block 地址 |
| **PIQ** (Prefetch Instruction Queue) | 待预取的地址队列，按顺序发送至 L2 总线 |
| **Prefetch Buffer** | FIFO 缓冲区，保存预取回的 cache blocks |
| **Branch Predictor + FTB** | 支持生成 large fetch blocks 的预测器 |

### 简图流程

```text
[Branch Predictor] → [FTQ] → [Prefetch Heuristics] → [PIQ] → [Prefetch Buffer] → [I-Cache]
```
## 4️⃣ 关键预取策略（Prefetching Heuristics）

Fetch Directed Prefetching（FDP）通过多种策略决定哪些 fetch blocks 值得被提前预取，以提高命中率、降低带宽浪费。

### ✅ 4.1 基于 FTQ 位置过滤（FTQ Entry Range Filtering）

- 只考虑 **FTQ 中第 2 至第 10 项** 的 fetch block 进行预取。
- 跳过第 1 项：距离太近，来不及隐藏 miss latency。
- 跳过第 11 项及之后：可能是分支误预测路径，预取浪费资源。

---

### ✅ 4.2 Cache Probe Filtering（缓存探测过滤）

利用空闲的 instruction cache 端口，**在实际预取前探测目标是否已在 I-cache 中**，以减少冗余传输：

- **Remove CPF（移除式探测）**：
  - 默认将所有候选加入 PIQ；
  - 若探测发现目标已存在于 I-cache，则从 PIQ 中移除该预取。

- **Enqueue CPF（入队前过滤）**：
  - 只有当探测确认目标不在 I-cache 中，才允许其进入 PIQ；
  - 更保守，带宽开销更小，但可能延迟有效预取。

---

### ✅ 4.3 Evicted Bit 标记机制（被驱逐块预取）

- FTB（Fetch Target Buffer）中的每个 entry 增加一个 `evicted bit`。
- 若某 cache block 从 I-cache 被驱逐，对应 FTB entry 的 bit 被置位；
- 下一次分支预测命中该 entry 时，触发预取该 block；
- 适合处理 **冲突驱逐** 场景，减少重复 miss。

---

### ✅ 4.4 Cache Miss Table（缓存缺失概率计数器）

- 每个 I-cache set 关联一个 **2-bit 饱和计数器**；
- 若某 set 的 miss 次数高（计数器值为 3），则标记该 set 对应的 fetch block 为“高优先级预取候选”；
- 每百万周期清零一次计数器，避免过时信息造成误判；
- 降低对低 miss 区域的冗余预取，提高 bus 利用率。

---

## 5️⃣ 性能评估（Summary of Results）

| 策略组合                 | 平均 IPC 提升 | 总线利用率 |
|--------------------------|----------------|-------------|
| 无过滤 FDP（NoFilt）     | 38%            | 67%         |
| Remove CPF               | 40%            | 56%         |
| Enqueue CPF              | 20%            | 17%         |
| Evict + Enqueue CPF      | 27%            | 17%         |
| 传统 Next-Line 预取（NLP） | 20%            | 极低        |

- **Remove CPF + Miss Table** 进一步降低总线使用率至 44%，性能几乎不变；
- **Evicted-only** 策略适用于总线极度受限情况，仅使用 6% 带宽也能提升 11% IPC。

---

## 6️⃣ 总结：FDP 相较于传统预取的优势

- ✅ 不依赖顺序执行，可预取 **预测路径**（包括跨多分支的路径）；
- ✅ 与前端 **分支预测器解耦**，即使 I-cache miss 也能继续工作；
- ✅ 可组合多种过滤策略，权衡 **性能 vs 带宽**；
- ✅ 可通过硬件简单实现（FIFO 缓冲 + 预取标志位）快速部署。

---

## 7️⃣ 推荐应用场景

- 多发射、乱序执行处理器（Out-of-Order Superscalar Cores）；
- 分支密集型程序路径；
- 高 IPC、深流水线设计；
- SMT 系统（每线程一个 FTQ，可并发预取）；


