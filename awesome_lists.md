# Awesome Lists Index

> Systematically tracking key GitHub repositories for VLM research. Includes assessments, focus areas, and update frequency.

---

## General MLLM

### BradyFU/Awesome-Multimodal-Large-Language-Models ⭐ 17.3k
- **URL**: https://github.com/BradyFU/Awesome-Multimodal-Large-Language-Models
- **Maintainer**: Nanjing University MiG Group (BradyFU)
- **Focus**: The most comprehensive MLLM compilation, covering Instruction Tuning / Hallucination / ICL / MCoT / RLHF / Benchmarks
- **Includes surveys**:
  - MME-Survey (2025, NeurIPS DB Highlight)
  - A Survey of Unified Multimodal Understanding and Generation (83 pages, 750+ references)
- **Update frequency**: High, 900+ commits
- **Recommended use**: Latest paper discovery, benchmark aggregation, hallucination research

**Table structure** (Multimodal Instruction Tuning section, most recent entries):

| Model | Venue | Date | Code |
|---|---|---|---|
| MiniCPM-o 4.5 | Blog | 2026-02-06 | [github](https://github.com/OpenBMB/MiniCPM-o) |
| DeepSeek-OCR 2 | DeepSeek | 2026-01-27 | [github](https://github.com/deepseek-ai/DeepSeek-OCR-2) |
| Seed1.8 | ByteDance | 2025-12-18 | - |
| Qwen3-VL | arXiv | 2025-11-26 | [github](https://github.com/QwenLM/Qwen3-VL) |
| Emu3.5 | arXiv | 2025-10-30 | [github](https://github.com/baaivision/Emu3.5) |
| VITA-E | arXiv | 2025-10-21 | [github](https://github.com/Tencent/VITA) |
| DeepSeek-OCR | arXiv | 2025-10-21 | [github](https://github.com/deepseek-ai/DeepSeek-OCR) |

---

## Unified Understanding-Generation Models

### showlab/Awesome-Unified-Multimodal-Models ⭐ 807
- **URL**: https://github.com/showlab/Awesome-Unified-Multimodal-Models
- **Maintainer**: Show Lab (NUS)
- **Focus**: Models unifying visual understanding and generation, organized chronologically
- **Latest entries (2025)**:
  - Reconstruction Alignment Improves Unified Multimodal Models (Sep 2025)
  - Uni-CoT: Towards Unified Chain-of-Thought Reasoning (Oct 2025)
  - OmniGen2 (Jun 2025)
  - UniFork (Jun 2025) — Y-shape architecture: shallow layers shared, deep layers separated
  - Show-o2 (Jun 2025)
  - MindOmni (May 2025) — RGPO reasoning generation
  - BLIP3-o (May 2025) — Flow matching over CLIP features
  - UniGen (May 2025)
  - ILLUME+ (Apr 2025) — Dual visual tokenization + diffusion refinement
  - UniTok (Feb 2025) — Unified tokenizer

### AIDC-AI/Awesome-Unified-Multimodal-Models
- **URL**: https://github.com/AIDC-AI/Awesome-Unified-Multimodal-Models
- **Maintainer**: Alibaba AIDC-AI
- **Focus**: Includes a comprehensive survey (arXiv:2505.02567) with three-category architecture taxonomy:
  1. Diffusion-based
  2. MLLM (AR)
  3. MLLM (AR + Diffusion)
- **Recommended use**: Unified model architecture comparison, tokenization strategy analysis

---

## Multimodal Reasoning / MCoT

### yaotingwangofficial/Awesome-MCoT ⭐ 977
- **URL**: https://github.com/yaotingwangofficial/Awesome-MCoT
- **Survey**: arXiv:2503.12605 (includes Chinese PDF version)
- **Directory structure**:
  - MCoT Datasets & Benchmarks
    - Training with rationale
    - Eval without rationale
    - Eval with rationale
  - Multimodal Reasoning via RL (RLVR section)
  - MCoT Over Various Modalities
    - Image / Video / 3D / Audio / Table & Chart / Cross-modal
  - MCoT Methodologies
    - Rationale Construction
    - Structural Reasoning
    - Information Enhancing
    - Objective Granularity
    - Multimodal Rationale
    - **Test-Time Scaling** (dedicated section)
  - Applications: Embodied AI / Agentic System / Autonomous Driving / Medical
- **Recommended use**: Essential reading for RLVR, MCoT, and TTS research

**Key papers (Multimodal RL track)**:
- VLM-R1 (arXiv 2504.07615)
- Vision-R1 (arXiv 2503.06749)
- R1-Zero's Aha Moment (arXiv 2503.05132)
- LMM-R1 (arXiv 2503.07536)
- G1: Bootstrapping Perception and Reasoning via RL (arXiv 2505.13426)
- VTool-R1: VLMs Learn to Think with Images via RL on Multimodal Tool Use
- PEARL: Perceptual-Evidence Anchored RL (arXiv 2511.18437)
- Critic-V: VLM Critics Help Catch VLM Errors (CVPR 2025)
- The Synergy Dilemma of Long-CoT SFT and RL

---

## Inference Efficiency / LLM-VLM Inference

### xlite-dev/Awesome-LLM-Inference
- **URL**: https://github.com/xlite-dev/Awesome-LLM-Inference
- **Focus**: Flash Attention, KV Cache compression, parallelism strategies, VLM token sparsification
- **VLM-related highlights**:
  - Dynamic-LLaVA (ICLR 2025) — Dynamic vision-language context sparsification
  - LOOK-M — Multimodal long-context KV cache optimization
  - MInference 1.0 (Microsoft) — Dynamic sparse attention for pre-filling acceleration
  - Inference-Time Hyper-Scaling (NVIDIA) — KV cache compression for TTS
- **Updates**: Continuously updated through 2026/03

---

## Embodied AI / VLA

### jonyzhang2023/awesome-embodied-vla-va-vln
- **URL**: https://github.com/jonyzhang2023/awesome-embodied-vla-va-vln
- **Focus**: VLA, VLN (Vision-Language Navigation), comprehensive Embodied AI coverage
- **Latest notable papers**:
  - OmniVLA (Microsoft Research, 2025) — Multi-sensor fusion VLA
  - pi0.6 (Physical Intelligence, 2025) — VLA that learns from experience
  - VLA-0 (Nvidia, 2025) — Zero modification building SOTA VLA
  - GraspVLA (CoRL 2025) — Pre-trained on 1 billion synthetic action data
  - GR-3 (ByteDance Seed, 2025)
  - UniVLA (2025)
- **Recommended use**: Robotic manipulation, navigation, and embodied reasoning

### fendouai/awesome-embodied-ai
- **URL**: https://github.com/fendouai/awesome-embodied-ai
- **Focus**: Embodied AI resources, including VLA models, simulation tools, robot datasets, and benchmarks
- **Recommended use**: Finding datasets and simulation environments alongside the VLA paper list

---

## VLM Architecture Taxonomy

### gokayfem/awesome-vlm-architectures
- **URL**: https://github.com/gokayfem/awesome-vlm-architectures
- **Focus**: Detailed breakdowns of mainstream VLM architectures (training pipelines, datasets, evaluations)
- **Models covered**: LLaVA series, PaliGemma 1/2, InternVL 2.5, Qwen2.5-VL, DeepSeek-VL2, Janus-Pro, IDEFICS series, and 30+ others
- **Recommended use**: Quick reference for architecture details and training configurations of specific models

---

## Video Understanding

### mbzuai-oryx/Video-LLM-Survey
- **URL**: https://github.com/mbzuai-oryx/Video-LLM-Survey
- **Focus**: Comprehensive survey of video understanding with LLMs/VLMs
- **Covers**: Temporal encoding, video tokenization, long video understanding
- **Recommended use**: Video VLM architecture comparison, temporal reasoning methods

---

## Document / OCR Understanding

### SCUT-DLVCLab/Document-AI-Recommendations
- **URL**: https://github.com/SCUT-DLVCLab/Document-AI-Recommendations
- **Focus**: Document AI including OCR, layout analysis, table recognition, document VQA
- **Notable entries**: DeepSeek-OCR series, GOT (General OCR Theory), TextMonkey
- **Recommended use**: Document understanding pipeline design, OCR benchmark tracking

---

## Agentic VLM / GUI Agents

### anthropics/anthropic-cookbook (Computer Use)
- **Focus**: Reference implementations for computer use agents
- **Related lists**:
  - [anthropics/courses](https://github.com/anthropics/courses) — Agent development tutorials
  - [WebArena](https://github.com/web-arena-x/webarena) — Web agent benchmark and environment
  - [OSWorld](https://github.com/xlang-ai/OSWorld) — OS-level agent benchmark
- **Recommended use**: Building and evaluating GUI/web/computer-use agents

---

## Multimodal Safety

### isXinLiu/MM-SafetyBench
- **URL**: https://github.com/isXinLiu/MM-SafetyBench
- **Focus**: Multimodal safety evaluation — visual jailbreaking, typographic attacks, cross-modal injection
- **Related**: VLSafe, FigStep, RTVLM benchmarks
- **Recommended use**: VLM safety evaluation, red-teaming methodology

---

## Other Specialized Topics

### Hallucination Detection
- [mala-lab/Awesome-Anomaly-Detection-with-LLM-VLM](https://github.com/mala-lab/Awesome-Anomaly-Detection-with-LLM-VLM)
  - Covers industrial anomaly detection, time-series anomalies, video anomalies + VLM methods
  - MMAD (ICLR 2025): Comprehensive benchmark for multimodal LLM industrial anomaly detection

### LLM Steering / Interpretability
- [ziansu/awesome-llm-steering](https://github.com/ziansu/awesome-llm-steering)
  - VLM-related: Reducing Hallucinations via Latent Space Steering (ICLR 2025)
  - VLM-In-the-Loop Policy Steering via Latent Alignment (ICLR 2025)

---

*Last updated: 2026-04-11*
