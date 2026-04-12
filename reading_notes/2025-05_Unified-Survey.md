# Unified Multimodal Understanding and Generation Models: A Survey

---

## Basic Information

| Field | Content |
|---|---|
| **Title** | Unified Multimodal Understanding and Generation Models: Advances, Challenges, and Opportunities |
| **arXiv** | arXiv:2505.02567 |
| **Venue** | arXiv (companion to AIDC-AI/Awesome-Unified-Multimodal-Models repo) |
| **Authors / Affiliations** | Xinjie Zhang, Jintao Guo et al. / AIDC-AI, Alibaba Group |
| **Date** | 2025-05 |
| **Tags** | `#survey` `#unified-model` `#taxonomy` |
| **Relevance to my work** | High |

---

## One-Sentence Summary

> Comprehensive survey that organizes the rapidly growing field of unified multimodal understanding-generation models into a three-category architecture taxonomy (Diffusion-based, MLLM-AR, MLLM-AR+Diffusion), covering training strategies, tokenization designs, and open challenges.

---

## Motivation (Problem)

**What deficiency of existing methods is this paper's entry point?**

The unified multimodal model field has seen explosive growth in 2024-2025, with dozens of new architectures (Janus, Emu3, Show-o, BAGEL, etc.) emerging rapidly. However, there was no systematic organization of these works along clear architectural axes. Prior surveys either focused narrowly on MLLMs for understanding or on diffusion models for generation, but not on the intersection where a single model handles both. This survey fills that gap by providing a principled taxonomy and comparative analysis.

---

## Method

**Three-category architecture taxonomy:**

1. **Diffusion-based models**: Extend diffusion frameworks with understanding capabilities. Generation remains the primary strength; understanding is bolted on via conditioning or auxiliary heads.

2. **MLLM (Autoregressive)**: Convert all modalities into discrete tokens and use a pure AR transformer for both understanding and generation. Representative works: Emu3, Chameleon, LaViT. Architecturally simple but image discretization loses pixel-level detail.

3. **MLLM (AR + Diffusion Hybrid)**: Use an AR backbone for language/reasoning and a diffusion module for high-fidelity image generation. Representative works: Janus, Show-o, BAGEL, BLIP3-o. Combines LLM reasoning strength with diffusion generation quality.

The survey also covers cross-cutting design dimensions: visual tokenization strategies (pixel VQ vs. semantic CLIP vs. dual-path), training pipelines (multi-stage alignment), and evaluation protocols.

---

## Key Findings

| Finding | Detail |
|---|---|
| Dual-path encoding is dominant | Single-encoder approaches (Chameleon) cause understanding-generation conflicts; decoupled encoding (Janus) is now mainstream |
| AR+Diffusion hybrids lead quality | Hybrid models achieve the best balance of understanding benchmarks and generation fidelity |
| Pure AR is simplest but limited | Emu3-style models scale cleanly but generation quality lags behind dedicated diffusion models |
| Visual tokenization is the bottleneck | The discrete vs. continuous token choice fundamentally constrains both task performance |
| Joint training causes interference | Understanding and generation tasks compete for shared capacity; negative transfer remains unsolved |
| Flow matching is a rising alternative | Rectified flow (JanusFlow, BLIP3-o) offers simpler training than full diffusion while maintaining quality |

---

## Strengths

1. Clear and practical three-category taxonomy that maps well to actual architectural decisions researchers face when designing unified models.
2. Covers a very broad set of recent works (2024-2025) with consistent comparative framing, making it a useful reference for quickly locating related methods.
3. Identifies concrete open problems (understanding-generation interference, unified CoT, quality gap vs. dedicated generators) that directly inform future research directions.

---

## Weaknesses / Questions

1. As a survey, it necessarily provides breadth over depth -- individual model analyses are relatively shallow compared to reading the original papers.
2. The taxonomy boundary between "Diffusion-based" and "AR+Diffusion" can be blurry for models that use diffusion as the primary backbone with light AR conditioning.
3. Limited quantitative cross-model comparison; the survey is largely qualitative and does not provide unified benchmark tables across all surveyed models.

---

## Relation to Prior Work

**Key works cited by this paper:**

- Janus / Janus-Pro (DeepSeek, 2024-2025): Decoupled visual encoding, first to systematically identify the encoding conflict
- Emu3 (BAAI, 2024): Pure next-token prediction paradigm for unified modeling
- Show-o (NUS ShowLab, 2025): Unified AR + diffusion scheduling within one transformer
- Chameleon (Meta, 2024): Early single-encoder unified model, illustrating the conflict problem
- BLIP3-o (Salesforce, 2025): Flow matching over CLIP semantic space

**Companion resource:**

- GitHub: AIDC-AI/Awesome-Unified-Multimodal-Models (actively maintained paper list)

---

## Implications

The taxonomy directly informs architecture selection for any new unified model project. The AR+Diffusion hybrid category appears to be the current sweet spot. The identified bottleneck in visual tokenization suggests that advances in tokenizer design (e.g., flow matching on semantic features, dynamic tokenization) may yield larger gains than scaling model parameters alone.

---

## Code / Data

- **Companion repo**: https://github.com/AIDC-AI/Awesome-Unified-Multimodal-Models
- **Paper**: https://arxiv.org/abs/2505.02567
- **No code/model release** (survey paper)

---

*Date read: 2026-04-11*
