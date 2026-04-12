# LLaVA Family In-Depth Analysis

> Covers LLaVA-OneVision (arXiv:2408.03326), LLaVA-NeXT (1.6/1.7), and LLaVA-CoT (arXiv:2411.10440).  
> The canonical open-source research testbed for vision-language model development.

---

## I. LLaVA-OneVision

### Core Innovation: Unified Single-Model Multi-Scenario VLM

**Problem Diagnosis**:  
Prior open-source VLMs typically specialized in one scenario (single-image OR video), requiring separate models and training pipelines for each modality. This fragmented approach prevented effective task transfer (任务迁移) across visual scenarios.

**LLaVA-OneVision's Solution**:  
A single model that simultaneously achieves SOTA on single-image, multi-image, and video benchmarks through progressive training with the AnyRes strategy.

### Architecture

```
Image/Video/Multi-Image
        |
  [SigLIP ViT-SO400M]  (384px base)
        |
  [AnyRes Grid Partitioning]
        |                        Stage 1: 729 tokens (base)
  [2-layer MLP Projector]       Stage 2: up to 5x tokens
        |                        Stage 3: up to 10x tokens
  [Qwen2 LLM Backbone]
        |
      Output
```

| Component | Design |
|---|---|
| Vision Encoder | SigLIP ViT-SO400M (384px) |
| Language Backbone | Qwen2 series (0.5B / 7B / 72B) |
| Projector | 2-layer MLP |
| Resolution Strategy | AnyRes with adaptive pooling |

### AnyRes Strategy (Dynamic Resolution)

**Key Insight**: Scaling resolution is more effective than scaling token count for visual understanding.

**Mechanism**:
1. Input image is partitioned into a grid of sub-images matching the ViT's native resolution
2. Each sub-image is encoded independently; a global thumbnail is also encoded
3. Pooling compresses the per-patch tokens to manage sequence length
4. Grid layout is chosen to match the image's native aspect ratio

**Progressive Training**: Maximum resolution and visual token count increase across three stages, enabling stable long-sequence training without sudden context-length jumps.

### Training Pipeline

```
Stage 1: Language-Image Alignment (Single-Image)
  +-- Pretrain MLP projector on caption data
  +-- 729 visual tokens, base resolution

Stage 2: High-Quality Visual Instruction Tuning
  +-- AnyRes enabled, up to ~3.6k visual tokens
  +-- Single-image SFT on curated instruction data

Stage 3: OneVision (Multi-Scenario Transfer)
  +-- Multi-image and video data added
  +-- Up to ~7.3k visual tokens
  +-- Task transfer emerges across scenarios
```

### Single-Image Benchmark Performance

| Benchmark | LLaVA-OV-7B | LLaVA-OV-72B | GPT-4o (ref) |
|---|---|---|---|
| MMBench | 80.8 | 86.6 | ~83 |
| MMStar | 61.7 | 66.2 | ~64 |
| MMMU (val) | 48.8 | 57.4 | ~69 |
| MathVista | 63.2 | 67.5 | ~63 |
| MME-P | 1580 | 1637 | -- |
| MMVet | 57.5 | 63.7 | -- |

**Notable**: LLaVA-OV-72B rivals GPT-4o on perception-heavy benchmarks while remaining fully open-source.

---

## II. LLaVA-NeXT Series (1.6 / 1.7)

### LLaVA-NeXT (v1.6): Dynamic High Resolution

**Core Contribution**: Introduced dynamic resolution to the LLaVA pipeline, increasing input from 336x336 to up to 672x672 / 336x1344 / 1344x336 (4x more pixels across 3 aspect ratios).

```
  LLaVA-1.5               LLaVA-NeXT (1.6)
  --------                 ----------------
  336x336 fixed     -->    Dynamic grid (up to 4 sub-images)
  ~576 visual tokens -->   ~2880 visual tokens
  CLIP ViT-L/14     -->    CLIP ViT-L/14 (reused connector)
```

**Design Efficiency**:
- Reuses the pretrained projector from LLaVA-1.5 (no re-pretraining needed)
- Still uses < 1M visual instruction tuning samples
- Supports Vicuna, Mistral, and Yi as LLM backbones

**Impact on Hallucination**: Higher resolution significantly reduces visual hallucination on fine-grained tasks (OCR, small-object recognition, document understanding).

### LLaVA-NeXT (v1.7 / Interleave)

Extended the architecture to handle multi-image and video inputs with interleaved image-text sequences. Key additions:

| Feature | Description |
|---|---|
| Multi-image support | Interleaved image-text input format |
| Video understanding | Frame sampling + temporal encoding |
| 3D understanding | Multi-view image processing |
| Stronger LLM backbones | Llama-3, Qwen-1.5 (up to 110B) |

### Why LLaVA-NeXT Mattered for Open-Source

LLaVA-NeXT demonstrated that **simple architectural improvements** (dynamic resolution, better data, stronger backbones) could close the gap with proprietary models, without requiring architectural novelty like Q-Former or Perceiver Resampler. This established the "ViT + MLP + LLM" paradigm as the dominant open-source recipe.

---

## III. LLaVA-CoT

### Core Innovation: Structured Multimodal Chain-of-Thought

**Problem**: Standard VLMs generate answers directly without explicit reasoning steps, limiting performance on complex multimodal reasoning tasks.

**LLaVA-CoT's Solution**: Train the model to autonomously produce structured, multi-stage reasoning chains.

### Four-Stage Reasoning Pipeline

```
Input (Image + Question)
        |
  [Stage 1: Summary]        -- Restate the problem
        |
  [Stage 2: Caption]        -- Describe relevant visual content
        |
  [Stage 3: Reasoning]      -- Step-by-step logical deduction
        |
  [Stage 4: Conclusion]     -- Final answer
```

### LLaVA-CoT-100k Dataset

| Property | Detail |
|---|---|
| Size | 99k image-QA pairs |
| Sources | Multiple VQA datasets (diverse domains) |
| Annotation | GPT-4o generates structured 4-stage reasoning |
| Format | Summary -> Caption -> Reasoning -> Conclusion |
| License | Open (available on HuggingFace) |

### SWIRES: Stage-Wise Retracing Search

**Mechanism**: A test-time scaling method that applies beam search at each reasoning stage independently.

```
Stage 1 --> [Candidate 1a] [Candidate 1b] [Candidate 1c]
                    |  (select best)
Stage 2 --> [Candidate 2a] [Candidate 2b]
                    |  (select best)
Stage 3 --> [Candidate 3a] [Candidate 3b]
                    |  (select best)
Stage 4 --> Final Answer
```

Unlike token-level beam search, SWIRES operates at the semantic stage level, making it far more compute-efficient while enabling meaningful exploration of reasoning paths.

### Performance

- Outperforms base model (Llama-3.2-11B-Vision-Instruct) by **+9.4%** across multimodal reasoning benchmarks
- Surpasses Gemini-1.5-Pro, GPT-4o-mini, and Llama-3.2-90B-Vision-Instruct with only 100k training samples
- Evaluated on: MMStar, MMBench, MMVet, MathVista, AI2D, HallusionBench

---

## IV. Architecture Comparison with Peer Models

| Design Dimension | LLaVA-OV | InternVL3 | Qwen2.5-VL |
|---|---|---|---|
| Vision Encoder | SigLIP-SO400M | InternViT-6B | Custom ViT (from scratch) |
| Projector | 2-layer MLP | MLP | MLP Merger (spatial grouping) |
| Resolution | AnyRes (grid) | Dynamic Tiles | Native Dynamic (no grid) |
| Position Encoding | Standard RoPE | V2PE (variable increment) | 2D-RoPE + MRoPE |
| Pre-training | Alignment then SFT | Native multimodal joint | Joint multimodal |
| Post-training | SFT only | MPO + Cascade RL | DPO / RLHF |
| Token Compression | Pooling | ViR (semantic routing) | Spatial patch grouping |

**Key Architectural Divergence**:
- LLaVA uses the simplest projector (plain MLP), prioritizing clean design over architectural novelty
- InternVL invests in a massive 6B-param vision encoder; LLaVA and Qwen use smaller encoders
- Qwen2.5-VL avoids grid-based AnyRes entirely, processing arbitrary resolutions natively

> For detailed analysis of InternVL3 and Qwen2.5-VL, see [internvl.md](internvl.md) and [qwen_vl.md](qwen_vl.md).

---

## V. Why LLaVA Became the Canonical Open-Source Research Testbed

### 1. Permissive Licensing

LLaVA models, code, and data are released under Apache 2.0 or similarly permissive licenses, enabling unrestricted academic and commercial use. This contrasts with models that inherit restrictive LLM licenses.

### 2. Clean, Modular Codebase

The "ViT + MLP Projector + LLM" architecture is deliberately minimal. Researchers can swap any component (encoder, projector, backbone) independently, making LLaVA the default testbed for ablation studies (消融实验) on VLM design choices.

### 3. Reproducibility and Data Transparency

All training data, hyperparameters, and training scripts are publicly available. The LLaVA-Instruct datasets became de facto standard training mixtures referenced across the field.

### 4. Community and Iteration Velocity

The LLaVA team (originating from UW-Madison / Microsoft Research) maintained rapid iteration (v1.0 -> 1.5 -> NeXT -> OneVision within ~12 months), each release accompanied by detailed blog posts and ablation analyses that served as practical tutorials for the community.

### 5. Downstream Adoption

LLaVA's architecture serves as the backbone for numerous derivative works: domain-specific VLMs (medical, remote sensing), efficiency research (token pruning, quantization), and alignment studies. The HuggingFace `transformers` library provides first-class LLaVA support.

---

## VI. Key Citations

```bibtex
@article{li2024llavaonevision,
  title={LLaVA-OneVision: Easy Visual Task Transfer},
  author={Li, Bo and Zhang, Yuanhan and Guo, Dong and Zhang, Renrui and Li, Feng and Zhang, Hao and Zhang, Kaichen and Li, Yanwei and Liu, Ziwei and Li, Chunyuan},
  journal={arXiv preprint arXiv:2408.03326},
  year={2024}
}

@misc{liu2024llavanext,
  title={LLaVA-NeXT: Improved Reasoning, OCR, and World Knowledge},
  author={Liu, Haotian and Li, Chunyuan and Li, Yuheng and Li, Bo and Zhang, Yuanhan and Shen, Sheng and Lee, Yong Jae},
  howpublished={\url{https://llava-vl.github.io/blog/2024-01-30-llava-next/}},
  year={2024}
}

@article{xu2024llavacot,
  title={LLaVA-CoT: Let Vision Language Models Reason Step-by-Step},
  author={Xu, Guowei and Jin, Peng and Hao, Li and Song, Yibing and Sun, Lichao and Yan, Junwei},
  journal={arXiv preprint arXiv:2411.10440},
  year={2024}
}

@inproceedings{liu2024llava15,
  title={Improved Baselines with Visual Instruction Tuning},
  author={Liu, Haotian and Li, Chunyuan and Li, Yuheng and Lee, Yong Jae},
  booktitle={CVPR},
  year={2024}
}
```

---

## VII. Research Implications

1. **AnyRes is the resolution scaling paradigm (AnyRes 是分辨率扩展范式)**: Grid-based dynamic resolution with pooling has become the standard approach adopted across open-source VLMs; understanding its trade-offs (token count vs. resolution vs. compute) is essential for any VLM efficiency research.
2. **Simplicity as a feature (简洁即特性)**: LLaVA's deliberately minimal architecture proves that a plain MLP projector suffices for competitive performance, challenging the need for complex cross-attention mechanisms like Q-Former.
3. **Structured CoT for multimodal (结构化思维链)**: LLaVA-CoT's stage-wise reasoning format and the SWIRES search method open a new direction for test-time compute scaling in VLMs, complementary to token-level approaches.
4. **Task transfer across visual scenarios (跨视觉场景迁移)**: LLaVA-OneVision's progressive training demonstrates that single-image, multi-image, and video capabilities can coexist and even reinforce each other within one model.

---

*Sources: arXiv:2408.03326, arXiv:2411.10440, llava-vl.github.io, github.com/LLaVA-VL/LLaVA-NeXT*
