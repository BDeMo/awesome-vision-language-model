# Awesome VLM Research — Personal Knowledge Base

> 基于 2025–2026 年顶会论文 + 技术报告 + GitHub Awesome 库的系统性整理。  
> 持续更新，覆盖 **模型格局 / 训练范式 / 推理增强 / 视觉编码效率 / 统一生成-理解 / Embodied AI**。

---

## 📁 目录结构

```
awesome-vlm-research/
├── README.md                   ← 本文件：导航总览
├── models/
│   ├── internvl.md             ← InternVL3 / InternVL3.5 深度分析
│   ├── qwen_vl.md              ← Qwen2.5-VL / Qwen3-VL 深度分析
│   └── unified_models.md       ← 统一理解-生成模型（Janus, Show-o, Emu3...）
├── topics/
│   ├── post_training.md        ← Post-training 技术路线（SFT→MPO→RLVR）
│   ├── reasoning.md            ← 多模态推理（MCoT, RLVR, TTS）
│   ├── visual_encoding.md      ← 视觉编码与 Token 压缩
│   ├── hallucination.md        ← 幻觉与奖励模型
│   └── embodied.md             ← Embodied VLM / VLA
├── benchmarks/
│   └── leaderboard.md          ← 关键 benchmark 与当前 SOTA 数字
├── reading_notes/
│   └── template.md             ← 论文阅读笔记模板
├── scripts/
│   └── fetch_paper.sh          ← 从 arXiv 快速抓取摘要
└── awesome_lists.md            ← 所有 Awesome 库索引
```

---

## 🔭 快速导航

### 想了解…

| 问题 | 去哪读 |
|---|---|
| 当前开源 SOTA 是谁，差距多少？ | [`benchmarks/leaderboard.md`](benchmarks/leaderboard.md) |
| InternVL3 和 Qwen2.5-VL 架构差异 | [`models/internvl.md`](models/internvl.md) + [`models/qwen_vl.md`](models/qwen_vl.md) |
| RLVR 怎么用在 VLM 上，有什么坑 | [`topics/post_training.md`](topics/post_training.md) |
| 多模态推理 / MCoT 的方法分类 | [`topics/reasoning.md`](topics/reasoning.md) |
| 视觉 token 怎么压缩，代价是什么 | [`topics/visual_encoding.md`](topics/visual_encoding.md) |
| 统一生成-理解架构哪家强 | [`models/unified_models.md`](models/unified_models.md) |
| VLM 用于机器人 / 具身 AI | [`topics/embodied.md`](topics/embodied.md) |
| 幻觉问题的根源与缓解 | [`topics/hallucination.md`](topics/hallucination.md) |

---

## 🗂 数据来源（Awesome 库）

详见 [`awesome_lists.md`](awesome_lists.md)。主要来源：

| 库 | Stars | 侧重 |
|---|---|---|
| [BradyFU/Awesome-Multimodal-Large-Language-Models](https://github.com/BradyFU/Awesome-Multimodal-Large-Language-Models) | 17.3k | 通用 MLLM，最全 |
| [showlab/Awesome-Unified-Multimodal-Models](https://github.com/showlab/Awesome-Unified-Multimodal-Models) | 807 | 统一生成-理解 |
| [AIDC-AI/Awesome-Unified-Multimodal-Models](https://github.com/AIDC-AI/Awesome-Unified-Multimodal-Models) | - | Alibaba 维护，附 survey |
| [yaotingwangofficial/Awesome-MCoT](https://github.com/yaotingwangofficial/Awesome-MCoT) | 977 | 多模态 CoT / RLVR |
| [xlite-dev/Awesome-LLM-Inference](https://github.com/xlite-dev/Awesome-LLM-Inference) | - | 推理效率 / KV cache |
| [jonyzhang2023/awesome-embodied-vla-va-vln](https://github.com/jonyzhang2023/awesome-embodied-vla-va-vln) | - | VLA / Embodied AI |
| [gokayfem/awesome-vlm-architectures](https://github.com/gokayfem/awesome-vlm-architectures) | - | VLM 架构图谱 |

---

## 📌 关键结论（执行摘要）

1. **预训练范式转变**：VLM 正在从"文本 LLM + 视觉 adapter"迁移到"native multimodal pre-training"（代表：InternVL3）。

2. **Post-training 标准流程**：`SFT → MPO/DPO → RLVR`，Cascade RL（InternVL3.5）是当前最完整的工业实践。

3. **RLVR 的根本缺陷**：只验证最终文字答案，忽略上游视觉感知正确性。PEARL 是当前最直接的解法。

4. **视觉 Token 效率**：ViR（动态路由压缩）+ DvD（ViT/LLM 分置 GPU）是 InternVL3.5-Flash 的效率基础；Qwen2.5-VL 的 Window Attention 将 ViT 复杂度从 O(n²) 降至 O(n)。

5. **统一模型核心矛盾**：理解需要高维语义编码，生成需要低级离散 token；Janus 系列通过解耦双路径解决，Emu3/BLIP3-o 用纯 AR 统一处理。

6. **三个结构性上限**：基础视觉感知（BABYVISION 44.4% 人机差距）、奖励模型精度（GPT-4o 仅 65.4%）、具身控制中视觉编码器的领域差距。

---

*Last updated: 2026-04-11*
