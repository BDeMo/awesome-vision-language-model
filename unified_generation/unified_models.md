# Unified Understanding-Generation Models (统一理解-生成模型)

> A model direction that unifies multimodal understanding (VQA, captioning, reasoning) and image/video generation within a single framework.

---

## I. Why Unification? (为什么需要统一)

Traditional division of labor:
- **Understanding models** (LLaVA, InternVL, Qwen-VL): excel at semantic understanding, reasoning, QA
- **Generation models** (DALL-E, SD, FLUX): excel at high-quality image synthesis

The cost of independent evolution: parameter duplication, limited cross-modal compositional ability, and inability to interleave generation and understanding within a unified context.

Potential advantages of unified models:
1. Unified in-context learning (view image, understand, then generate -- all in one conversation flow)
2. Parameter sharing to reduce deployment costs
3. Emergent new capabilities (e.g., generating visual answers after reasoning)

---

## II. Core Architecture Contradiction: Encoding Requirements for Understanding vs. Generation

**Janus (CVPR 2025)** was the first work to systematically identify this contradiction:

| Task | Information Requirement | Suitable Encoder |
|---|---|---|
| Multimodal understanding | High-dimensional semantic features | SigLIP (continuous semantic encoding) |
| Visual generation | Low-level pixel discrete tokens | VQ tokenizer |

**Previous mistake**: Chameleon and others used a single encoder to handle both roles simultaneously, causing conflicts.

---

## III. Mainstream Architecture Taxonomy

According to the AIDC-AI survey (arXiv:2505.02567), unified models fall into three categories:

### Type 1: Pure Autoregressive (MLLM-AR, 纯自回归)

All modalities (text, image, video, audio) are converted to discrete tokens and processed uniformly by an AR transformer.

**Representative works**:
- **Emu3** (BAAI, 2024): Pure next-token prediction, "Emu3: Next-Token Prediction is All You Need"
- **Emu3.5** (arXiv:2510.26583, 2025): Extended to a world learner, with enhanced video and 3D understanding

**Pros**: Architecturally simple; can directly reuse LLM scaling experience  
**Cons**: Image discretization loses details; generation quality struggles to match dedicated diffusion models

### Type 2: AR + Diffusion Hybrid (MLLM-AR + Diffusion)

Uses AR models for understanding/planning and diffusion models for high-fidelity generation.

**Representative works**:
- **Show-o / Show-o2** (NUS ShowLab, 2025): AR processes text tokens, diffusion processes image tokens, unified scheduling within the same transformer
- **BAGEL** (2025): GPT-4o-level unified model
- **BLIP3-o** (May 2025): Flow matching over CLIP features (semantic space rather than pixel space), improving generation diversity and prompt alignment

**Pros**: High generation quality; understanding capability leverages LLM  
**Cons**: Two generation heads add complexity; training objective coordination is difficult

### Type 3: Latent Space Alignment Framework (隐空间对齐框架)

Explicitly projects different modalities into a shared latent space, using alignment modules for cross-modal retrieval and translation.

**Representative works**:
- **OmniBridge** (Sep 2025): Bidirectional alignment module for efficient cross-modal retrieval

---

## IV. Janus Series (DeepSeek) Detailed Analysis

### Janus (CVPR 2025, arXiv:2410.13848)

**Core Design**: Decoupled visual encoding paths with a shared AR transformer backbone.

```
Understanding path: Image -> SigLIP encoder -> Understanding Adaptor -> LLM
Generation path:    Image -> VQ tokenizer -> Generation Adaptor -> LLM
Text path:          Text -> LLM tokenizer -> LLM
                                    |
                          Unified AR Transformer
                                    |
                      Understanding output (LLM head) / Generation output (Image head)
```

**Three-stage training**:
1. Stage I: Train adaptors and image head (LLM frozen)
2. Stage II: Joint pre-training (unfreeze LLM, keep both encoders frozen)
3. Stage III: SFT (unfreeze understanding encoder)

### Janus-Pro (arXiv:2501.17811, 2025.01)

Improvements over Janus:
1. Optimized training strategy (redesigned ImageNet warm-up phase in Stage II)
2. Scaled up training data
3. Larger model (7B)

**Result**: Simultaneous improvement in understanding and text-to-image instruction following, with enhanced generation stability.

### JanusFlow (2024.11)

The simplest architecture combining autoregressive modeling with **rectified flow** (flow matching).  
Flow matching achieves generation quality close to diffusion models, but is simpler and more stable to train.

---

## V. Unified Tokenization: Core Technical Challenge (统一 Token 化)

Design space for visual tokenization:

| Strategy | Representative | Understanding | Generation Quality |
|---|---|---|---|
| Pixel-level VQ | Emu3, Janus generation path | Medium | Medium |
| Semantic-level (CLIP/SigLIP) | Janus understanding path | Strong | Weak (no pixel details) |
| Dual-path (semantic + pixel) | ILLUME+, Janus | Strong | Strong |
| Flow matching on CLIP | BLIP3-o | Strong | Strong (semantically aligned generation) |
| Dynamic tokenization | LaViT | Strong | Strong (adaptive token count) |

**2025 consensus**: A single encoder cannot simultaneously satisfy understanding and generation; dual-path or hybrid approaches are the current optimal solution.

---

## VI. Frontier Developments (2025 H2 -- 2026)

| Paper | Date | Contribution |
|---|---|---|
| OmniGen2 | Jun 2025 | Advanced multimodal generation exploration |
| UniFork | Jun 2025 | Y-shaped architecture: shallow sharing + deep separation (浅层共享 + 深层分离) |
| Show-o2 | Jun 2025 | Improved native unified model |
| MindOmni | May 2025 | RGPO: introducing reasoning into generation (Reasoning Generation Policy Optimization) |
| Selftok | May 2025 | Discrete visual tokens for autoregressive generation, compatible with diffusion inference |
| BLIP3-o | May 2025 | Flow matching over semantic CLIP space |
| Reconstruction Alignment | Sep 2025 | Reconstruction alignment to improve unified models |
| Uni-CoT | Oct 2025 | Unified CoT reasoning across text and vision |

---

## VII. Open Questions

1. **Quality vs. unification trade-off**: Generation quality of unified models still generally falls below dedicated diffusion models (SD 3, FLUX).
2. **Understanding-generation interference (理解-生成干扰)**: The two tasks interfere with each other during joint training; how to minimize negative transfer under shared parameters?
3. **Unified CoT**: Can a model embed visual generation within its reasoning chain ("draw the intermediate steps")? This remains an open question.

---

## VIII. Key Citations

```bibtex
@inproceedings{wu2025janus,
  title={Janus: Decoupling Visual Encoding for Unified Multimodal Understanding and Generation},
  author={Wu, Chengyue and Chen, Xiaokang and ...},
  booktitle={CVPR},
  year={2025}
}

@article{chen2025januspro,
  title={Janus-Pro: Unified Multimodal Understanding and Generation with Data and Model Scaling},
  author={Chen, Xiaokang and Wu, Zhiyu and ...},
  journal={arXiv preprint arXiv:2501.17811},
  year={2025}
}

@article{zhang2025unified_survey,
  title={Unified Multimodal Understanding and Generation Models: Advances, Challenges, and Opportunities},
  author={Zhang, Xinjie and Guo, Jintao and ...},
  journal={arXiv preprint arXiv:2505.02567},
  year={2025}
}
```

---

*Sources: arXiv:2410.13848, arXiv:2501.17811, arXiv:2505.02567, showlab/Awesome-Unified-Multimodal-Models*
