# DeepSeek-VL Family In-Depth Analysis

> Covers DeepSeek-VL (arXiv:2403.05525) and DeepSeek-VL2 (arXiv:2412.10302).  
> The first major open-source VLM series built on Mixture-of-Experts, demonstrating that sparse activation achieves dense-model-level performance at a fraction of the compute.

---

## I. DeepSeek-VL (V1)

### Hybrid Vision Encoder

The original DeepSeek-VL (March 2024) introduced a dual-encoder design combining **SigLIP** (384x384, semantic features) with **SAM-B** (1024x1024, fine-grained low-level features). The motivation: CLIP-family encoders excel at semantic representation but struggle with detailed spatial and textual perception.

```
Image -----> SigLIP (384x384)  ---> MLP Projector --+
   |                                                 |--> Concat --> MLP --> LLM Embeddings
   +---> SAM-B (1024x1024) ---> MLP Projector ------+
```

Training followed three stages: adaptor warmup, joint vision-language pre-training, and supervised fine-tuning. Models were offered at 1.3B and 7B scales based on the DeepSeek-LLM backbone.

---

## II. DeepSeek-VL2: MoE-Based Architecture

### Design Philosophy: Sparse over Dense

DeepSeek-VL2 (December 2024) replaced the dense LLM backbone with **DeepSeekMoE**, achieving competitive performance against models with 3-5x more activated parameters. The core insight: for vision-language tasks, most input tokens only require a subset of expert capacity, making MoE a natural fit.

### Architecture Overview

```
High-Res Image --> [Dynamic Tiling] --> [SigLIP-SO400M-384] --> [Pixel Shuffle 2x2]
                                              |
                                        27x27 -> 14x14 per tile (196 tokens)
                                              |
                                     [VL Adaptor (MLP)] --> DeepSeekMoE LLM --> Output
                                                                |
                                                    Multi-head Latent Attention (MLA)
                                                    + 64 Routed Experts + 2 Shared Experts
```

### Model Variants

| Variant | Total Params | Activated Params | MoE Base | Routed / Shared Experts | Top-K |
|---|---|---|---|---|---|
| DeepSeek-VL2-Tiny | 3B | ~1.0B | DeepSeekMoE-3B | 64 / 2 | 6 |
| DeepSeek-VL2-Small | 16B | ~2.8B | DeepSeekMoE-16B | 64 / 2 | 6 |
| DeepSeek-VL2 | 27B | ~4.5B | DeepSeekMoE-27B | 64 / 2 | 6 |

### Dynamic Tiling Strategy (Dynamic Resolution)

Unlike fixed-resolution approaches, DeepSeek-VL2 segments high-resolution images into 384x384 local tiles plus one global thumbnail. Each tile is encoded by SigLIP into 27x27 = 729 embeddings (dim=1152), then compressed via a 2x2 pixel shuffle to 14x14 = 196 tokens. Row-end markers (`<tile_newline>`) are appended for spatial awareness.

**Token budget rule**: dynamic tiling is applied to at most 2 images per input; when 3+ images are present, all images are padded to 384x384 without tiling.

### Multi-head Latent Attention (MLA)

MLA compresses the Key-Value cache into low-rank latent vectors (rank=512 for Small/Full), drastically reducing KV-cache memory during inference. This is critical for high-throughput serving where visual tokens dominate context length.

### Routing Strategy

| Variant | Gating Function | Notes |
|---|---|---|
| Tiny / Small | Softmax | Standard top-K softmax routing |
| Full (27B) | Sigmoid | Load-balancing via sigmoid gating |

---

## III. Benchmark Performance

### DeepSeek-VL2 Variant Comparison

| Benchmark | VL2-Tiny (1.0B) | VL2-Small (2.8B) | VL2 (4.5B) | GPT-4o (ref) |
|---|---|---|---|---|
| DocVQA | 88.9 | 92.3 | **93.3** | 92.8 |
| OCRBench | 809 | 830 | 834 | 736 |
| ChartQA | 81.0 | 84.5 | **86.0** | 85.7 |
| InfoVQA | 66.1 | 74.9 | **78.1** | 79.2 |
| TextVQA | 80.7 | 82.6 | **84.2** | -- |
| MMMU (val) | 41.8 | 48.5 | **51.1** | 69.1 |
| MathVista (testmini) | 53.6 | 59.4 | **62.8** | -- |
| MMStar | 45.9 | 52.4 | **54.2** | -- |
| AI2D | 71.6 | 76.1 | **79.4** | -- |

**Key takeaway**: DeepSeek-VL2 (4.5B activated) matches or exceeds GPT-4o on OCR/document benchmarks while activating only ~17% of its total 27B parameters.

---

## IV. Document Understanding and OCR Capabilities

DeepSeek-VL2 demonstrates particularly strong OCR and document understanding, driven by:

1. **Dynamic tiling** preserving fine text at native resolution
2. **Pre-training data mix** with ~70% VL data including large-scale OCR, document parsing, and chart interpretation corpora (~800B image-text tokens total)
3. **Pixel shuffle compression** that retains spatial layout information critical for table and form parsing

The model excels at structured document extraction (invoices, receipts, academic papers) and multi-language OCR scenarios, making it competitive with specialized document AI systems.

---

## V. Relationship to Janus Series

DeepSeek's multimodal ecosystem spans both understanding and generation:

| Model | Task | Architecture | Key Innovation |
|---|---|---|---|
| DeepSeek-VL2 | Understanding only | MoE + SigLIP | Sparse activation for efficiency |
| Janus | Unified (understand + generate) | Decoupled visual encoding | Separate encoders for understanding vs. generation |
| Janus-Pro | Unified (scaled) | Janus + data/model scaling | GenEval 0.80 (vs. DALL-E 3's 0.67) |
| JanusFlow | Unified + rectified flow | Autoregressive + rectified flow | Superior image synthesis quality |

**Architectural connection**: Janus identified that understanding requires semantic encoders (SigLIP) while generation requires discrete VQ tokenizers -- a contradiction resolved by decoupled visual encoding within a single transformer. DeepSeek-VL2 focuses exclusively on the understanding side but shares the SigLIP encoder choice.

> For detailed Janus architecture analysis, see [`unified_models.md`](../unified_generation/unified_models.md).

---

## VI. DeepSeek-R1 and Visual Reasoning Transfer

DeepSeek-R1's GRPO (Group Relative Policy Optimization) training paradigm has catalyzed a wave of visual reasoning research:

- **VLM-R1**: directly applies R1's GRPO to VLMs, achieving strong gains on vision-intensive mathematical reasoning
- **Vision-R1** (arXiv:2503.06749): incentivizes explicit reasoning chains in multimodal models
- **VTool-R1**: teaches VLMs to generate interleaved visual-textual chains of thought via tool use

The core transfer insight: R1's reinforcement learning recipe (reward shaping without SFT warm-up on reasoning traces) generalizes from text-only to multimodal settings, suggesting that reasoning capability is largely modality-agnostic once grounded in a strong LLM backbone.

> For comprehensive reasoning transfer analysis, see [`topics/reasoning.md`](../reasoning/reasoning.md).

---

## VII. MoE vs. Dense: Architectural Comparison with InternVL3

| Dimension | DeepSeek-VL2 (MoE) | InternVL3 (Dense) |
|---|---|---|
| LLM Architecture | DeepSeekMoE (sparse) | Qwen2.5 (dense) |
| Activated / Total Params | 4.5B / 27B (~17%) | 78B / 78B (100%) |
| KV-Cache Strategy | MLA (latent compression) | Standard KV-Cache |
| Vision Encoder | SigLIP-SO400M-384 | InternViT-6B |
| High-Res Strategy | Dynamic tiling (384x384 tiles) | Dynamic resolution |
| Pre-training Paradigm | Two-stage (text LLM then VL) | Native multimodal joint pre-training |
| Inference FLOPs (per token) | Low (sparse routing) | High (all params active) |
| Throughput Advantage | High (MLA + MoE) | Lower per-GPU, higher quality ceiling |

**Conclusion**: MoE trades total parameter count for inference efficiency -- DeepSeek-VL2 activates ~17% of parameters per token, making it 3-5x cheaper to serve than equivalently-performing dense models. However, dense models like InternVL3 retain advantages in tasks requiring full-capacity reasoning and benefit from simpler training dynamics.

---

## VIII. Key Citations

```bibtex
@article{wu2024deepseekvl2,
  title={DeepSeek-VL2: Mixture-of-Experts Vision-Language Models for Advanced Multimodal Understanding},
  author={Wu, Zhiyu and Liu, Xiaokang and Pan, Zizheng and others},
  journal={arXiv preprint arXiv:2412.10302},
  year={2024}
}

@article{lu2024deepseekvl,
  title={DeepSeek-VL: Towards Real-World Vision-Language Understanding},
  author={Lu, Haoyu and Liu, Wen and Zhang, Bo and others},
  journal={arXiv preprint arXiv:2403.05525},
  year={2024}
}

@article{wu2024janus,
  title={Janus: Decoupling Visual Encoding for Unified Multimodal Understanding and Generation},
  author={Wu, Chengyue and Chen, Xiaokang and Wu, Zhiyu and others},
  journal={arXiv preprint arXiv:2410.13848},
  year={2024}
}

@article{chen2025januspro,
  title={Janus-Pro: Unified Multimodal Understanding and Generation with Data and Model Scaling},
  author={Chen, Xiaokang and Wu, Zhiyu and others},
  journal={arXiv preprint arXiv:2501.17811},
  year={2025}
}
```

---

## IX. Research Implications

1. **MoE is viable for VLMs (MoE 路线可行性)**: DeepSeek-VL2 proves that sparse activation does not sacrifice multimodal understanding quality, opening a practical path for deploying large VLMs at scale.
2. **Dynamic tiling generalizes well (动态分块的通用性)**: The tile-based high-resolution strategy with pixel shuffle compression achieves strong OCR/document results without task-specific modules, and is adoptable by other architectures.
3. **MLA for multimodal serving (MLA 对多模态推理的价值)**: Latent KV-cache compression is especially impactful when visual tokens dominate context length, a lesson applicable to any long-context VLM deployment.
4. **R1 reasoning transfers cross-modally (R1 推理跨模态迁移)**: GRPO-style RL from DeepSeek-R1 successfully transfers to vision-language reasoning, suggesting that future VLMs should incorporate RL post-training as a standard recipe.

---

*Sources: arXiv:2412.10302, arXiv:2403.05525, arXiv:2410.13848, arXiv:2501.17811, github.com/deepseek-ai/DeepSeek-VL2*
