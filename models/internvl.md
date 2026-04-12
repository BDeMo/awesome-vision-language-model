# InternVL 系列深度分析

> 覆盖 InternVL3（arXiv:2504.10479）和 InternVL3.5（arXiv:2508.18265）。  
> 当前开源多模态模型的绝对 SOTA 代表。

---

## 一、InternVL3

### 核心创新：Native Multimodal Pre-Training

**问题诊断**：  
传统路线（文本 LLM → 视觉 adapter 对齐）的根本矛盾在于：桥接模态差距需要 OCR 辅助数据、精细的参数冻结策略，以及多阶段 fine-tuning schedule，以防止语言能力退化。

**InternVL3 的解法**：  
从预训练阶段起，同时暴露于多模态数据与纯文本语料，在**单一预训练阶段**联合习得语言与视觉能力。

**衍生效果**（反直觉的重要结论）：  
InternVL3 系列的**纯语言能力超过同规模的 Qwen2.5 Chat**，证明联合预训练并非以语言为代价。

### 架构组件

| 组件 | 设计 |
|---|---|
| 视觉编码器 | InternViT-6B（448px-V2.5） |
| 语言主干 | Qwen2.5 系列（不同规模） |
| 位置编码 | **V2PE**（Variable Visual Position Encoding） |
| Projector | MLP |

**V2PE（关键创新）**：  
对视觉 token 使用更小、更灵活的位置增量（而非文本 token 的均匀 +1），大幅扩展多模态上下文处理能力，无需过度延伸位置窗口。

### Post-Training Pipeline

```
Pre-Training → SFT → MPO（Mixed Preference Optimization）→ Test-Time Scaling
```

- **MPO**：混合偏好优化，结合 DPO 与 contrastive loss，对推理任务尤其有效
- **Test-Time Scaling**：Best-of-N 采样 + VisualPRM-v1 作为 critic 选最优

### 性能

| Benchmark | InternVL3-78B | GPT-4o |
|---|---|---|
| MMMU | **72.2** | ~69 |
| RealWorldQA | **78.0** | 75.4 |
| WildVision | 73.6 | **80.6** |
| VSI-Bench（空间推理） | **48.4** | < InternVL3 |

---

## 二、InternVL3.5

### 核心创新 1：Cascade RL

**动机**：单阶段 RLVR 容易不稳定，难以兼顾探索与收敛。

**设计**：两阶段渐进强化：

```
Stage 1: MPO（离线 RL）
  └─ 使用 preference pairs，稳定收敛，粗对齐

Stage 2: GSPO（在线 RL）
  └─ 在线采样，精细对齐，专注推理链质量
```

**效果**：整体推理性能 +16.0%（vs InternVL3）。

### 核心创新 2：Visual Resolution Router（ViR）

**问题**：不同图像区域的语义复杂度差异极大，统一压缩率是次优的。

**设计**：对每张图像的每个 patch，基于语义丰富度路由至适当的压缩率（高密度 patch 保留更多 token，低密度 patch 大力压缩）。

**效果**：最多减少 50% 视觉 token，性能几乎无损。

### 核心创新 3：Decoupled Vision-Language Deployment（DvD）

将 ViT（视觉编码器）和 LLM 分置于不同 GPU，最大化计算并行性与硬件利用率。DvD 与 ViR 可以无缝组合，实现 4.05× 推理加速。

### 核心创新 4：Visual Consistency Learning（ViCO）

**目的**：将 ViR 集成进 post-training，使模型在不同压缩率下产生一致的响应。

**设计**：
```
给定样本，每个图像 patch 分别以 256 token 和 64 token 两种粒度表示，
训练目标：最小化两种表示下响应分布的 KL 散度。
参考模型（frozen）+ 当前模型共同参与，类似 DPO 的对齐框架。
```

**产物**：InternVL3.5-Flash（高效推理版本）。

### Test-Time Scaling 的实现细节

**Deep Thinking**：激活 Thinking mode，引导模型在生成答案前显式分解步骤、验证中间结论。

**Parallel Thinking**：Best-of-N + VisualPRM-v1.1 作为 critic 从多个推理候选中选最优。

**重要观察**：  
TTS 对推理类任务有效；对感知/理解任务（模型已足够强），激活 TTS 无显著提升——说明感知能力与推理能力的扩展规律不同。

### 性能排名（综合均分）

```
GPT-5           76.5
Gemini-2.5 Pro  75.1
─────────────────────── 闭源天花板
InternVL3.5-241B 72.6
GLM-4.5V-106B   70.5
InternVL3.5-38B  70.4
InternVL3.5-14B  67.6
─────────────────────── 开源主力
Qwen2.5-VL-72B   58.8
GPT-4o           56.9
```

---

## 三、关键引用

```bibtex
@article{zhu2025internvl3,
  title={InternVL3: Exploring Advanced Training and Test-Time Recipes for Open-Source Multimodal Models},
  author={Zhu, Jinguo and Wang, Weiyun and Chen, Zhe and ...},
  journal={arXiv preprint arXiv:2504.10479},
  year={2025}
}

@article{wang2025internvl3_5,
  title={InternVL3.5: Advancing Open-Source Multimodal Models in Versatility, Reasoning, and Efficiency},
  author={Wang, Weiyun and Gao, Zhangwei and ...},
  journal={arXiv preprint arXiv:2508.18265},
  year={2025}
}

@article{wang2024mpo,
  title={Enhancing the Reasoning Ability of Multimodal Large Language Models via Mixed Preference Optimization},
  author={Wang, Weiyun and Chen, Zhe and ...},
  journal={arXiv preprint arXiv:2411.10442},
  year={2024}
}
```

---

## 四、研究启示

1. **V2PE 思路可推广**：对视觉 token 使用异质位置增量，比固定 RoPE 更灵活，值得在其他架构中验证。
2. **ViCO 的潜力**：将视觉 token 压缩率纳入 post-training 一致性对齐，是 efficiency-aware post-training 的新范式。
3. **Cascade RL 的通用性**：离线预热 + 在线精调的两阶段设计，在稳定性上优于直接在线 RLVR，值得跟进。

---

*Sources: arXiv:2504.10479, arXiv:2508.18265, internvl.github.io*
