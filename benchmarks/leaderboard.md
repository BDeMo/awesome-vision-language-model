# Benchmark 与 SOTA 排行

> 更新至 2026-04-11。综合多模态 benchmark 的当前最优数字。

---

## 一、综合排行（开源端，InternVL3.5 均分）

基准集合：MMBench-v1.1 / MMStar / BLINK / HallusionBench / AI2D / OCRBench / MMVet / MME-RealWorld / MVBench / VideoMME / MMMU / MathVista / MathVision / MathVerse / DynaMath / WeMath / LogicVista / MATH500 / AIME24 / AIME25 / GPQA / MMLU-Pro / GAOKAO / IFEval / SGP-Bench / VSI-Bench / ERQA / SpaCE-10 / OmniSpatial

| 模型 | 均分 | 类型 |
|---|---|---|
| GPT-5 | 76.5 | 闭源 |
| Gemini-2.5 Pro | 75.1 | 闭源 |
| **InternVL3.5-241B-A28B** | **72.6** | 开源 SOTA |
| GLM-4.5V-106B-A12B | 70.5 | 开源 |
| InternVL3.5-38B | 70.4 | 开源 |
| InternVL3.5-14B | 67.6 | 开源 |
| Step-3-321B-A38B | 65.9 | 闭源 |
| Claude 3.7 Sonnet | 65.3 | 闭源 |
| InternVL3.5-8B | 65.2 | 开源 |
| InternVL3.5-20B-A4B | 64.4 | 开源 |
| MiMo-VL-RL-7B | 63.6 | 开源 |
| GLM-4.1V-9B | 62.2 | 开源 |
| InternVL3.5-4B | 60.8 | 开源 |
| **Qwen2.5-VL-72B** | **58.8** | 开源 |
| Kimi-VL-2506-16B-A3B | 58.8 | 开源 |
| GPT-4o | 56.9 | 闭源 |
| Qwen2.5-VL-32B | 55.0 | 开源 |
| InternVL3.5-2B | 53.8 | 开源 |
| Gemma-3-27B | 50.9 | 开源 |
| Qwen2.5-VL-7B | 50.7 | 开源 |

---

## 二、分维度 SOTA

### MMMU（多学科大学级知识推理）

| 模型 | 分数 |
|---|---|
| Gemini-2.5 Pro | ~75 |
| GPT-5 | ~76 |
| InternVL3.5-241B | 72.6+ |
| InternVL3-78B | 72.2（开源 SOTA，截至发布） |
| Qwen2.5-VL-72B | 70.2 |
| InternVL3.5-38B | 70.4 |

### 数学推理（MathVista / MathVision）

| 模型 | MathVista | 备注 |
|---|---|---|
| STEP3-VL-10B | - | AIME2025: 94.43%（TTS） |
| Qwen2.5-VL-72B | 74.8 | |
| Qwen2.5-VL-7B | ~68 | 小模型强基线 |

### 空间推理（VSI-Bench）

| 模型 | 分数 |
|---|---|
| InternVL3-8B | 42.1（开源领先） |
| InternVL3-38B | 48.9 |
| InternVL3-78B | 48.4 |
| GPT-4o | < InternVL3 |
| Gemini-1.5 Flash/Pro | < InternVL3 |

### GUI 交互（ScreenSpot-V2）

| 模型 | 分数 |
|---|---|
| STEP3-VL | 92.61% |

### 视觉奖励模型（VL-RewardBench）

| 模型 | 准确率 |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| LLaMA-3.2-90B | 53.9% |
| Qwen2-VL-72B | 43.0% |

### 基础视觉感知（BABYVISION）

| 模型 | 准确率 |
|---|---|
| 成年人 | 94.1% |
| Gemini3-Pro-Preview | 49.7%（最优模型） |
| 3 岁儿童 | ~50% |
| 多数前沿 MLLM | < 3 岁儿童水平 |

---

## 三、关键 Benchmark 说明

### 理解与推理

| Benchmark | 侧重 | 难度 |
|---|---|---|
| MMMU | 大学多学科知识 + 推理 | 高 |
| MathVista | 视觉数学推理 | 高 |
| MathVision | 复杂数学场景图 | 极高 |
| MathVerse | 数学场景版本变体 | 高 |
| BLINK | 基础视觉感知（非语言需要的感知） | 中 |
| AI2D | 科学图表理解 | 中 |
| GPQA | 专家级科学问答 | 极高 |

### 幻觉与可靠性

| Benchmark | 侧重 |
|---|---|
| HallusionBench | 视觉幻觉综合评测 |
| POPE | 对象幻觉（存在性） |
| MME-RealWorld | 真实世界高分辨率场景 |

### 视频理解

| Benchmark | 侧重 |
|---|---|
| VideoMME | 长短视频综合 |
| MVBench | 多维度视频理解 |
| LongVideoBench | 长视频 QA |

### Agentic / GUI

| Benchmark | 侧重 |
|---|---|
| ScreenSpot-V2 | GUI 元素定位 |
| SGP-Bench | 多步骤 GUI 任务规划 |

### 空间推理

| Benchmark | 侧重 |
|---|---|
| VSI-Bench | 3D 空间智能 |
| ERQA | 环境推理 |
| SpaCE-10 | 空间关系理解 |
| OmniSpatial | 全面空间认知 |
| MINDCUBE | 跨视角空间心理模型（近随机猜测） |

---

## 四、重要注意事项

1. **Benchmark 污染**：GPT-5、Gemini 2.5 Pro 等闭源模型在部分 benchmark 上存在训练集污染，JEE Advanced 2025 实验显示闭源模型在泄露后分数下降更多。
2. **评测工具**：OpenCompass、VLMEvalKit 是主流评测框架，同一模型在不同工具下分数可能有差异。
3. **空间推理是共同薄弱点**：无论开源还是闭源，所有模型在 VSI-Bench、MINDCUBE 等空间推理任务上表现显著落后于人类，是共同的研究缺口。

---

*Sources: arXiv:2508.18265 (InternVL3.5), arXiv:2504.10479 (InternVL3), VL-RewardBench, BABYVISION benchmark*
