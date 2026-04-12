# Janus-Pro: Unified Multimodal Understanding and Generation with Data and Model Scaling

---

## Basic Information

| Field | Content |
|---|---|
| **Title** | Janus-Pro: Unified Multimodal Understanding and Generation with Data and Model Scaling |
| **arXiv** | arXiv:2501.17811 |
| **Venue** | arXiv (Jan 2025) |
| **Authors / Affiliations** | Xiaokang Chen, Zhiyu Wu, Xingchao Liu, Zizheng Pan, Wen Liu, Zhenda Xie, Xingkai Yu, Chong Ruan / DeepSeek-AI |
| **Date** | 2025-01-29 |
| **Tags** | `#unified-model` `#dual-pathway` `#understanding-generation` |
| **Relevance to my work** | High |

---

## One-Sentence Summary

> Janus-Pro scales the Janus framework -- decoupled dual visual encoding within a unified autoregressive transformer -- through optimized training recipes and larger data/model sizes, achieving state-of-the-art results among unified multimodal models for both understanding and generation.

---

## Motivation (Problem)

**What deficiency of existing methods is this paper's entry point?**

Unified multimodal models face a fundamental tension: visual understanding demands high-dimensional semantic features (best served by encoders like SigLIP), while visual generation requires low-level pixel-faithful discrete tokens (best served by VQ tokenizers). Prior works such as Chameleon used a single visual encoder for both roles, causing representational conflicts that degraded performance on one or both tasks. The original Janus identified this contradiction and proposed decoupled encoding, but was limited by model scale (1.3B) and training data volume. Janus-Pro asks: can systematic scaling of data, model size, and training strategy push the decoupled-encoding paradigm to match or surpass task-specific specialist models?

---

## Method

**Core design: Decoupled dual visual encoding + unified AR transformer**

```
Understanding path: Image -> SigLIP-L (384x384) -> Understanding Adaptor -> LLM
Generation path:    Image -> VQ Tokenizer (LlamaGen, 16x downsample) -> Generation Adaptor -> LLM
Text path:          Text  -> LLM Tokenizer -> LLM
                                    |
                          Unified AR Transformer (DeepSeek-LLM)
                                    |
                      Understanding output (text head) / Generation output (image head)
```

**Key improvements over Janus:**

1. **Optimized training strategy** -- Redesigned Stage II with an ImageNet-based warm-up phase before large-scale pre-training, stabilizing the generation pathway before joint optimization.
2. **Data scaling** -- Substantially expanded both understanding and generation training corpora with higher-quality data curation.
3. **Model scaling** -- Scaled from 1.3B to two variants: Janus-Pro-1B (DeepSeek-LLM-1.5B base) and Janus-Pro-7B (DeepSeek-LLM-7B base).

**Three-stage training pipeline** (inherited from Janus):
- Stage I: Train adaptors and image head only (LLM frozen)
- Stage II: Joint pre-training with ImageNet warm-up (unfreeze LLM, keep encoders frozen)
- Stage III: Supervised fine-tuning (unfreeze understanding encoder)

---

## Experiments

**Understanding benchmarks (Janus-Pro-7B vs. prior unified models):**

| Benchmark | Janus-Pro-7B | Janus-1.3B | TokenFlow-XL | Show-o |
|---|---|---|---|---|
| MMBench | ~80+ | ~69 | -- | -- |
| SEED-Bench | ~76+ | ~70 | -- | -- |
| POPE | ~87+ | ~87 | -- | -- |
| GQA | ~60+ | -- | -- | -- |

**Generation benchmarks (Janus-Pro-7B):**

| Benchmark | Janus-Pro-7B | DALL-E 3 | SDXL | Janus-1.3B |
|---|---|---|---|---|
| GenEval (overall) | ~0.80 | 0.67 | 0.55 | 0.61 |
| DPG-Bench | ~84+ | 83.5 | -- | -- |

**Key ablations:**
- ImageNet warm-up in Stage II is critical: removing it causes generation quality to degrade significantly while understanding stays roughly flat.
- Data scaling contributes more than model scaling alone -- larger data with 1B model can outperform smaller data with 7B model on generation.

---

## Strengths

1. **Principled architecture**: The decoupled dual-pathway design elegantly resolves the encoding conflict between understanding and generation without introducing excessive architectural complexity -- a single shared transformer backbone keeps inference simple.
2. **Strong generation results**: GenEval score of ~0.80 surpasses DALL-E 3 (0.67) and SDXL (0.55), demonstrating that autoregressive unified models can compete with dedicated diffusion-based generators on compositional benchmarks.
3. **Practical scaling recipe**: The paper provides clear, reproducible insights on training strategy (ImageNet warm-up), data scaling, and model scaling, making it a useful reference for building unified models.

---

## Weaknesses / Questions

1. **Limited generation resolution**: Generation uses a 16x downsample VQ tokenizer, producing images at relatively modest resolution compared to state-of-the-art diffusion models (FLUX, SD3) that generate at 1024x1024+. Perceptual quality on complex scenes likely lags behind dedicated generators.
2. **Base LLM is relatively dated**: Built on DeepSeek-LLM (not DeepSeek-V2/V3), which limits the reasoning and instruction-following ceiling. The understanding benchmarks, while strong among unified models, remain below contemporary understanding-only models (e.g., InternVL 2.5, Qwen2.5-VL).
3. **No video or interleaved generation**: The model handles only single-image understanding and text-to-image generation. It does not address video understanding/generation or interleaved image-text generation, limiting its applicability as a truly general-purpose multimodal system.

---

## Relation to Prior Work

**Key works cited by this paper:**

- **Janus** (CVPR 2025, arXiv:2410.13848): Direct predecessor; introduced the decoupled visual encoding idea. Janus-Pro is its scaled successor.
- **Show-o** (NUS ShowLab): AR + discrete diffusion hybrid for unified understanding and generation within a single transformer. Different approach to the same problem -- uses masked token prediction for generation rather than pure AR.
- **Emu3** (BAAI): Pure next-token prediction for both understanding and generation using a single VQ tokenizer. Represents the "single encoder" alternative that Janus explicitly argues against.
- **Chameleon** (Meta): Early unified model using a single VQ-VAE for both tasks, which Janus identified as suboptimal due to encoding conflicts.
- **LlamaGen**: Provides the VQ tokenizer used in Janus-Pro's generation pathway.

**Subsequent works building on this line:**

- **JanusFlow**: Replaces VQ-based AR generation with rectified flow matching, improving generation quality.
- **BAGEL**, **BLIP3-o**, **Show-o2**: Later unified models (2025) that push the frontier further.

---

## Implications for My Research

- The decoupled dual-pathway principle is now validated at scale: understanding and generation encoders should be separate. This has become a design consensus in 2025.
- The three-stage training pipeline with ImageNet warm-up is a reusable recipe for any project combining understanding and generation objectives.
- For projects focused on understanding only, the Janus-Pro results confirm that SigLIP remains a strong visual encoder choice -- consistent with its use in DeepSeek-VL2, InternVL, and others.

---

## Code / Data

- **Code**: [https://github.com/deepseek-ai/Janus](https://github.com/deepseek-ai/Janus)
- **Model weights**: [Janus-Pro-7B on HuggingFace](https://huggingface.co/deepseek-ai/Janus-Pro-7B), [Janus-Pro-1B](https://huggingface.co/deepseek-ai/Janus-Pro-1B)
- **License**: MIT (code), DeepSeek Model License (weights)

---

*Date read: 2026-04-11*
