# Awesome 库索引

> 系统性追踪 VLM 研究的关键 GitHub 库。含评价、侧重方向、更新频率。

---

## 通用 MLLM

### BradyFU/Awesome-Multimodal-Large-Language-Models ⭐ 17.3k
- **地址**：https://github.com/BradyFU/Awesome-Multimodal-Large-Language-Models
- **维护者**：南京大学 MiG 组（BradyFU）
- **侧重**：最全面的 MLLM 汇总，覆盖 Instruction Tuning / Hallucination / ICL / MCoT / RLHF / Benchmark
- **包含 survey**：
  - MME-Survey（2025，NeurIPS DB Highlight）
  - A Survey of Unified Multimodal Understanding and Generation（83页，750+ 参考文献）
- **更新频率**：高，900+ commits
- **推荐用途**：最新论文入口、benchmark 汇总、hallucination 方向

**表格结构**（Multimodal Instruction Tuning 部分，选取最新）：

| 模型 | Venue | 日期 | 代码 |
|---|---|---|---|
| MiniCPM-o 4.5 | Blog | 2026-02-06 | [github](https://github.com/OpenBMB/MiniCPM-o) |
| DeepSeek-OCR 2 | DeepSeek | 2026-01-27 | [github](https://github.com/deepseek-ai/DeepSeek-OCR-2) |
| Seed1.8 | ByteDance | 2025-12-18 | - |
| Qwen3-VL | arXiv | 2025-11-26 | [github](https://github.com/QwenLM/Qwen3-VL) |
| Emu3.5 | arXiv | 2025-10-30 | [github](https://github.com/baaivision/Emu3.5) |
| VITA-E | arXiv | 2025-10-21 | [github](https://github.com/Tencent/VITA) |
| DeepSeek-OCR | arXiv | 2025-10-21 | [github](https://github.com/deepseek-ai/DeepSeek-OCR) |

---

## 统一理解-生成模型

### showlab/Awesome-Unified-Multimodal-Models ⭐ 807
- **地址**：https://github.com/showlab/Awesome-Unified-Multimodal-Models
- **维护者**：Show Lab（NUS）
- **侧重**：统一图文理解与生成的模型，按时间顺序组织
- **最新条目**（2025年）：
  - Reconstruction Alignment Improves Unified Multimodal Models（Sep 2025）
  - Uni-CoT: Towards Unified Chain-of-Thought Reasoning（Oct 2025）
  - OmniGen2（Jun 2025）
  - UniFork（Jun 2025）—— Y-shape 架构，浅层共享、深层分离
  - Show-o2（Jun 2025）
  - MindOmni（May 2025）—— RGPO 推理生成
  - BLIP3-o（May 2025）—— Flow matching over CLIP features
  - UniGen（May 2025）
  - ILLUME+（Apr 2025）—— 双视觉 tokenization + diffusion 精炼
  - UniTok（Feb 2025）—— 统一 tokenizer

### AIDC-AI/Awesome-Unified-Multimodal-Models
- **地址**：https://github.com/AIDC-AI/Awesome-Unified-Multimodal-Models
- **维护者**：Alibaba AIDC-AI
- **侧重**：附带完整 survey（arXiv:2505.02567），三类架构分类：
  1. Diffusion-based
  2. MLLM (AR)
  3. MLLM (AR + Diffusion)
- **推荐用途**：统一模型架构对比、tokenization 策略分析

---

## 多模态推理 / MCoT

### yaotingwangofficial/Awesome-MCoT ⭐ 977
- **地址**：https://github.com/yaotingwangofficial/Awesome-MCoT
- **Survey**：arXiv:2503.12605（含中文版 PDF）
- **目录结构**：
  - MCoT Datasets & Benchmarks
    - Training with rationale
    - Eval without rationale
    - Eval with rationale
  - Multimodal Reasoning via RL（RLVR 专区）
  - MCoT Over Various Modalities
    - Image / Video / 3D / Audio / Table & Chart / Cross-modal
  - MCoT Methodologies
    - Rationale Construction
    - Structural Reasoning
    - Information Enhancing
    - Objective Granularity
    - Multimodal Rationale
    - **Test-Time Scaling**（独立章节）
  - Applications: Embodied AI / Agentic System / Autonomous Driving / Medical
- **推荐用途**：RLVR、MCoT、TTS 方向必读

**关键论文（Multimodal RL 方向）**：
- VLM-R1（arXiv 2504.07615）
- Vision-R1（arXiv 2503.06749）
- R1-Zero's Aha Moment（arXiv 2503.05132）
- LMM-R1（arXiv 2503.07536）
- G1: Bootstrapping Perception and Reasoning via RL（arXiv 2505.13426）
- VTool-R1：VLMs Learn to Think with Images via RL on Multimodal Tool Use
- PEARL：Perceptual-Evidence Anchored RL（arXiv 2511.18437）
- Critic-V：VLM Critics Help Catch VLM Errors（CVPR 2025）
- The Synergy Dilemma of Long-CoT SFT and RL

---

## 推理效率 / LLM-VLM Inference

### xlite-dev/Awesome-LLM-Inference
- **地址**：https://github.com/xlite-dev/Awesome-LLM-Inference
- **侧重**：Flash Attention、KV Cache 压缩、并行策略、VLM token 稀疏化
- **VLM 相关重点**：
  - Dynamic-LLaVA（ICLR 2025）—— 动态视觉-语言上下文稀疏化
  - LOOK-M —— 多模态长上下文 KV cache 优化
  - MInference 1.0（Microsoft）—— 动态稀疏注意力加速 pre-filling
  - Inference-Time Hyper-Scaling（NVIDIA）—— KV cache 压缩用于 TTS
- **更新**：持续更新至 2026/03

---

## Embodied AI / VLA

### jonyzhang2023/awesome-embodied-vla-va-vln
- **地址**：https://github.com/jonyzhang2023/awesome-embodied-vla-va-vln
- **侧重**：VLA、VLN（Vision-Language Navigation）、具身 AI 综合
- **最新重要论文**：
  - OmniVLA（Microsoft Research, 2025）—— 多传感器融合 VLA
  - π0.6（Physical Intelligence, 2025）—— 从经验中学习的 VLA
  - VLA-0（Nvidia, 2025）—— Zero modification building SOTA VLA
  - GraspVLA（CoRL 2025）—— 10亿合成动作数据预训练
  - GR-3（ByteDance Seed, 2025）
  - UniVLA（2025）
- **推荐用途**：机器人操控、导航、具身推理方向

---

## VLM 架构图谱

### gokayfem/awesome-vlm-architectures
- **地址**：https://github.com/gokayfem/awesome-vlm-architectures
- **侧重**：主流 VLM 架构详解（训练 pipeline、数据集、评估）
- **覆盖模型**：LLaVA系列、PaliGemma 1/2、InternVL 2.5、Qwen2.5-VL、DeepSeek-VL2、Janus-Pro、IDEFICS系列等 30+ 模型
- **推荐用途**：快速查阅某个模型的架构细节和训练设置

---

## 其他专项

### 幻觉检测
- [mala-lab/Awesome-Anomaly-Detection-with-LLM-VLM](https://github.com/mala-lab/Awesome-Anomaly-Detection-with-LLM-VLM)
  - 覆盖工业异常检测、时序异常、视频异常 + VLM 方法
  - MMAD（ICLR 2025）：多模态 LLM 工业异常检测综合 benchmark

### LLM Steering / Interpretability
- [ziansu/awesome-llm-steering](https://github.com/ziansu/awesome-llm-steering)
  - VLM 相关：Reducing Hallucinations via Latent Space Steering（ICLR 2025）
  - VLM-In-the-Loop Policy Steering via Latent Alignment（ICLR 2025）

---

*更新日期：2026-04-11*
