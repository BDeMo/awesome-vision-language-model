# Post-Training 技术路线

> 覆盖 2024–2025 年 VLM post-training 的完整演化链：SFT → DPO/MPO → RLVR。

---

## 一、标准 Pipeline

```
Pre-Training
    │
    ▼
SFT（Supervised Fine-Tuning）
    │ 多模态指令-响应对
    ▼
MPO / DPO（偏好对齐）
    │ chosen-rejected pairs，preference optimization
    ▼
RLVR（Reinforcement Learning with Verifiable Rewards）
    │ 在线采样 + 可验证奖励信号
    ▼
Test-Time Scaling（推理时扩展）
    │ Best-of-N + VisualPRM
    ▼
[可选] Cascade RL（InternVL3.5 的两阶段 RL）
```

---

## 二、SFT：基础但关键

**数据质量 vs 数据规模**：对 VLM 来说，高质量小数据集的 SFT 效果优于低质量大数据集（在小参数量模型上尤其显著）。

**来源**：
- 人工标注的多模态 QA 对
- 蒸馏自更大模型的推理链（LLaMA3.2-90B-Vision 作为 teacher）
- 合成数据（Qwen2.5-Math 生成数学 CoT，Qwen2.5-Coder 生成代码推理）

**三阶段 SFT（STEP3-VL 的做法）**：
1. 文本主导推理的 SFT（先激活语言推理）
2. 多模态整合 SFT（视觉-语言联合对齐）
3. RLVR 精调

---

## 三、MPO（Mixed Preference Optimization）

InternVL 系列提出，核心是混合多种偏好信号：

```python
Loss = α * DPO_loss(chosen, rejected) 
     + β * contrastive_loss(pos, neg)
     + γ * SFT_loss(correct_answer)
```

**优势**：  
- 相比纯 DPO，对多步推理更友好（DPO 对长链推理的偏好对构造困难）
- 混合目标提高训练稳定性

**参考**：arXiv:2411.10442（MPO 原始论文）

---

## 四、RLVR：原理与主流实现

### 核心思想

用**可验证奖励**（verifiable reward）替代人工打分：

- **数学/科学推理**：答案可程序化验证（对/错）
- **代码生成**：单元测试执行结果
- **视觉感知**：GT bbox 的 IoU、OCR 识别率

奖励信号明确、无歧义，避免 reward model 的误差累积。

### 主流算法

| 算法 | 特点 | 使用场景 |
|---|---|---|
| GRPO（Group Relative Policy Optimization） | 组内相对奖励，无需 critic 模型 | 最广泛，Qwen-VL 系列 |
| GSPO | GRPO 的在线精调版本 | InternVL3.5 Stage 2 |
| PPO | 经典，需要 value network | 计算代价高 |

**GRPO 原理简述**：
```
对同一输入采样 G 个响应，
reward_i = r(y_i) - mean(r_j)，j ∈ [1,G]
以组内相对奖励作为 advantage，更新策略
```

### InternVL3.5 的 Cascade RL

```
Stage 1（MPO，离线）：
  - 使用 preference pairs（人工或模型生成）
  - 稳定收敛，粗粒度对齐
  - 避免在线采样的早期不稳定性

Stage 2（GSPO，在线）：
  - 在线采样新响应
  - 细粒度精调，专注推理链质量
  - 依赖 Stage 1 的稳定初始化
```

**RL 训练的反直觉观察**（STEP3-VL）：
- 推理任务：随着 RL 迭代，响应长度先升后降——模型学会"剪枝冗余探索 token"
- 感知任务（如 grounding）：length diminishment（长度缩短），集中于正确视觉答案

---

## 五、RLVR 的根本缺陷：感知盲视

**问题**（PEARL，arXiv:2511.18437）：

现有 RLVR 只验证最终文字输出，完全忽略视觉感知层：

```
错误感知 → 错误推理链 → 恰好正确的答案（reward hacking）
正确感知 → 错误推理 → 错误答案（被惩罚，但感知没错）
```

模型被强化的是"能产生正确文字答案"，而不是"正确感知后再推理"。

**PEARL 的解法**：

```
For each reasoning QA instance:
  1. 生成 Perception Checklist（一组可验证的感知子问题）
     e.g., "图中的物体是什么颜色?" "文字是什么?"
  2. 先验证感知子问题（获得感知奖励）
  3. 只有感知正确时，才允许策略更新（感知门控）
  4. 在感知正确的基础上，继续推理并获得推理奖励
```

**效果**：MathVerse +9.7%（绝对值）。

---

## 六、Test-Time Scaling（TTS）

### Best-of-N + Process Reward Model（PRM）

```
给定问题 q，采样 N 个推理链 {y_1, ..., y_N}
PRM 对每个链打分（step-level 奖励）
选最高分者作为最终答案
```

**VisualPRM**（InternVL 团队）：专为视觉推理设计的 PRM，训练于多步推理过程的细粒度标注。

### Parallel Thinking（STEP3-VL 的 PaCoRe）

```
并行生成 K 条视觉假设（每条基于不同推理路径）
→ 交叉检验（cross-check）
→ 综合（synthesis）为最终答案
```

本质是多智能体式推理，不依赖单一链，抗 hallucination 更强。

### TTS 的适用边界

TTS 对**推理任务**（数学、科学、逻辑）效果显著；对**感知/理解任务**（模型已足够强）往往无明显提升——两类任务的 scaling 规律不同。

---

## 七、Reward Model 的质量瓶颈

RLVR 的上限被 reward model 的精度约束。VL-RewardBench 的关键数据：

| 模型 | VL-RewardBench 准确率 |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| Qwen2-VL-72B | 43.0%（接近随机） |
| LLaMA-3.2-90B | 53.9% |

VL-GenRM 分数与 MMMU-Pro（Best-of-N）的 Pearson r > 0.9，说明 reward model 质量直接决定 TTS 上限。  
**结论**：在改进 policy 之前，改进 VL-GenRM 的回报可能更大。

---

## 八、关键论文清单

| 论文 | arXiv | 贡献 |
|---|---|---|
| MPO | 2411.10442 | 混合偏好优化，InternVL 系列基础 |
| PEARL | 2511.18437 | 感知门控 RLVR，解决感知盲视 |
| VLM-R1 | 2504.07615 | stable R1-style VLM |
| Vision-R1 | 2503.06749 | 视觉 RL 推理激励 |
| R1-Zero's Aha Moment | 2503.05132 | 2B 非 SFT 模型的视觉推理涌现 |
| LMM-R1 | 2503.07536 | 3B 规模的强推理能力，两阶段规则 RL |
| VL-RewardBench | CVPR 2025 | VL 奖励模型评测，揭示质量问题 |
| Critic-V | CVPR 2025 | VLM critic 提供细粒度反馈 |
| The Synergy Dilemma | 2025 | Long-CoT SFT 与 RL 的协同与对立 |

---

*Sources: arXiv:2411.10442, arXiv:2511.18437, yaotingwangofficial/Awesome-MCoT, VL-RewardBench*
