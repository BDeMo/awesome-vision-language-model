# 多模态推理：MCoT 与 Test-Time Scaling

> 基于 Awesome-MCoT（arXiv:2503.12605）及 2025 年 CVPR/NeurIPS/ICLR 相关工作。

---

## 一、分类体系（来自 Awesome-MCoT Survey）

### 按数据模态
- Image CoT（最成熟）
- Video CoT
- 3D CoT（空间推理）
- Audio & Speech CoT
- Table & Chart CoT
- Cross-modal CoT

### 按方法论

```
MCoT Methodologies
├── Rationale Construction（推理链构建）
│   ├── 蒸馏（大模型生成 CoT → 小模型 SFT）
│   └── 合成数据生成
├── Structural Reasoning（结构化推理）
│   ├── Tree-of-Thought
│   ├── Graph-of-Thought
│   └── MCTS（蒙特卡洛树搜索）
├── Information Enhancing（信息增强）
│   ├── 外部工具调用（VTool-R1）
│   ├── 检索增强
│   └── 视觉感知前置（PEARL）
├── Objective Granularity（目标粒度）
│   ├── Outcome Reward（结果奖励）
│   └── Process Reward（过程奖励，PRM）
├── Multimodal Rationale（多模态推理中间体）
│   └── 视觉 token 作为中间推理步骤
└── Test-Time Scaling
    ├── Best-of-N + PRM
    ├── MCTS
    └── Parallel CoT（PaCoRe）
```

---

## 二、核心方法详解

### 2.1 从 LLM 推理到 VLM 推理的迁移

DeepSeek-R1 等工作在纯文本推理上的成功，引发了将 RLVR 迁移至 VLM 的浪潮：

| 工作 | 模型规模 | 关键贡献 |
|---|---|---|
| VLM-R1（arXiv:2504.07615） | 7B | 稳定可泛化的 R1 风格 VLM |
| Vision-R1（arXiv:2503.06749） | 7B | 多模态 LLM 推理能力激励 |
| R1-Zero's Aha Moment（arXiv:2503.05132） | 2B | 非 SFT 模型的视觉推理涌现，关键消融 |
| LMM-R1（arXiv:2503.07536） | 3B | 两阶段规则 RL，极小模型强推理 |
| G1（arXiv:2505.13426） | 通用 | Bootstrap 感知与推理能力 |

**重要消融（R1-Zero）**：直接对 2B 非 SFT 模型做 RLVR，在视觉推理上出现了类似语言模型"aha moment"的涌现，说明 RLVR 并非必须依赖大规模 SFT 热身。

### 2.2 感知-推理的协同（PEARL）

**核心洞察**：传统 RLVR 验证最终答案，但忽略推理链是否建立在正确感知之上。

**实验证据**：将错误感知上的推理链强行对齐到正确答案，会强化模型产生"表面正确但感知错误"的输出——这是 reward hacking 的一种。

**PEARL 设计**：
```
每个推理实例 → 生成 Perception Checklist（感知子问题集）
                    ↓
               验证感知子问题（R_perception）
                    ↓ 感知正确？
              Yes → 继续推理，获得 R_reasoning
              No  → 拒绝策略更新（感知门控）
```

### 2.3 Critic-in-the-Loop（Critic-V，CVPR 2025）

**设计**：独立 Critic VLM 提供自然语言反馈，而非标量奖励。

```
Reasoner VLM → 生成推理链
Critic VLM  → 识别细粒度错误和逻辑不一致
             → 自然语言反馈 → 更新 Reasoner
```

**优势**：自然语言反馈能捕捉推理链中的微妙错误，标量奖励做不到。

**效果**：在 23/24 项对比实验中一致提升 Qwen2-VL-7B 和 DeepSeek-VL-7B 的性能。

### 2.4 VTool-R1：视觉工具调用推理

VLMs Learn to Think with Images via RL on Multimodal Tool Use（2025）

**核心**：让 VLM 学会在推理链中战略性地调用视觉工具（边缘检测、OCR、裁剪放大等），将视觉工具整合进 RL 框架的 reward function。

---

## 三、多模态 CoT 的 Benchmark

### 按评测类型分类

**不含推理链评测**（evaluation without rationale）：
- MMMU（university-level multi-discipline）
- MathVista（视觉数学推理）
- MathVerse（数学场景图理解）
- MathVision（复杂视觉数学）
- BLINK（视觉感知能力评测）

**含推理链评测**（evaluation with rationale）：
- ProcessBench（推理步骤的正确性）
- VisualPRM-Bench（视觉过程奖励模型评测）

**推理训练数据集**：
- MAmmoTH-VL（大规模指令调优+推理）
- LLaVA-CoT 数据集（step-by-step visual reasoning）

---

## 四、Test-Time Scaling 方法汇总

### 4.1 Best-of-N（BoN）

最简单的 TTS：采样 N 条推理链，用 PRM 或 ORM 打分，选最优。

**VisualPRM（InternVL 团队）**：专为视觉推理过程设计的 PRM，step-level 打分。

### 4.2 MCTS（蒙特卡洛树搜索）

```
MCTS-Automated Structured Thinking（2025）
  └─ 用 MCTS 构建推理树
  └─ 每个节点评估后继节点的潜在价值
  └─ 推理路径由树搜索引导
```

**问题**：计算代价高，实际部署困难。

### 4.3 Parallel CoT（PaCoRe，STEP3-VL）

```
并行生成 K 条视觉假设（基于不同推理入口）
    ↓
Cross-check（相互验证一致性）
    ↓
Synthesize（综合为最终答案）
```

**STEP3-VL 在 AIME2025 上达到 94.43%（10B 参数）**，是当前小参数量模型的 SOTA。

### 4.4 Deep Thinking（显式步骤分解）

InternVL3.5、STEP3-VL 等：激活 Thinking mode，引导模型将复杂问题分解为逻辑步骤，验证中间结论后再给出最终答案。类似 o1/o3 的内部推理。

---

## 五、应用方向

### 具身 AI 中的推理

- SpatialCoT：坐标对齐 + CoT 用于具身任务规划
- EmbodiedGPT：通过具身推理链做视觉-语言预训练
- Memory-Driven Multimodal CoT：长时域任务规划中的记忆驱动推理

### 自动驾驶

- PKRD-CoT：多模态 LLM 在自动驾驶中的统一 CoT 提示
- 支持感知、规划、决策的统一推理框架

### 医学

- MCoT 用于医学影像诊断推理链生成
- 要求推理链可解释、步骤可追溯

---

## 六、当前局限

1. **基础视觉感知的硬上限**（BABYVISION）：
   - 当前 SOTA 模型（Gemini3-Pro-Preview）仅 49.7%，成年人 94.1%
   - 四类系统失败：细粒度纹理、跟踪同一性、3D 想象力、抽象模式归纳
   - RLVR 可改善空间/模式任务，对视觉跟踪无效

2. **CoT 与 RL 的协同困境（The Synergy Dilemma）**：
   - Long-CoT SFT 与 RLVR 并非总是互补
   - 过长的 SFT CoT 会降低 RL 探索效率
   - 需要寻找两者的最优组合点

3. **多模态 CoT 的可验证性问题**：
   - 数学/科学类答案容易验证（可程序化）
   - 开放性视觉推理（如艺术理解、情感推断）难以设计可验证奖励

---

*Sources: arXiv:2503.12605, yaotingwangofficial/Awesome-MCoT, arXiv:2511.18437 (PEARL)*
