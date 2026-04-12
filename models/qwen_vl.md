# Qwen-VL Series In-Depth Analysis

> Covers Qwen2.5-VL (arXiv:2502.13923) and Qwen3-VL (arXiv:2511.21631).  
> The most widely adopted open-source VLM series as a foundation model for downstream research.

---

## I. Qwen2.5-VL

### Architecture Overview

```
Image/Video -> [Native Dynamic-Resolution ViT] -> [MLP Merger] -> Qwen2.5 LLM -> Output
                   |                                  |
            Window Attention                  Spatially adjacent patch
            + 2D-RoPE                         grouping & compression
            + MRoPE (video temporal dim)
```

### Core Architecture Innovations

#### 1. Native Dynamic-Resolution ViT (Trained from Scratch)

**Key Difference from InternVL**: InternVL uses a pre-trained InternViT; Qwen2.5-VL's ViT is trained from scratch, purpose-built for dynamic resolution.

**Design Details**:
- Images are resized to multiples of 28, with stride=14 to generate patches
- Supports arbitrary aspect ratios without normalization or padding
- Videos support dynamic FPS sampling, extending dynamic resolution to the temporal dimension

#### 2. Window Attention (Efficiency Core)

| Attention Type | Complexity | Qwen2.5-VL |
|---|---|---|
| Full Attention (Qwen2-VL) | O(n^2) | No |
| Window + Full Hybrid | O(n) | Yes |

**Implementation**: Most layers use local window attention; a few layers still use global full attention to maintain cross-region perception. Computational cost drops from quadratic to linear, which is especially critical for high-resolution images and long videos.

#### 3. 2D-RoPE and MRoPE (Multimodal RoPE)

- **2D-RoPE**: Assigns two-dimensional positional encoding to visual patches in the ViT, natively perceiving image spatial structure
- **MRoPE**: Adds temporal-dimension rotary position encoding for video frames, supporting second-level event localization in hour-long videos without traditional temporal normalization

#### 4. MLP-based Vision-Language Merger

**Problem**: The patch sequence produced by ViT is extremely long; feeding it directly into the LLM is prohibitively expensive.

**Design**: Groups spatially adjacent patches, concatenates them, and projects through a two-layer MLP into the LLM embedding dimension. This is a lossless local compression (preserving spatial relationships), simpler and more effective than approaches like Q-Former.

### Capability Features

| Capability | Implementation Mechanism |
|---|---|
| High-resolution image understanding | Native dynamic-resolution ViT |
| Hour-long video understanding | Dynamic FPS + MRoPE |
| Document/table/chart understanding | Fine-grained perception pre-training (细粒度感知预训练) |
| Computer operation (GUI Agent) | Coordinate understanding + fine-grained visual grounding |
| Mathematical reasoning | Qwen2.5 LLM backbone |

### Scale Configurations

| Scale | Parameters | Positioning |
|---|---|---|
| Qwen2.5-VL-3B | 3B | Edge deployment / resource-constrained scenarios |
| Qwen2.5-VL-7B | 7B | Commonly used research baseline |
| Qwen2.5-VL-32B | 32B | Strong open-source model |
| Qwen2.5-VL-72B | 72B | Flagship, MMMU 70.2 |

### Performance

| Benchmark | Qwen2.5-VL-72B | Notes |
|---|---|---|
| MMMU | 70.2 | Mid-tier among open-source |
| MathVista | 74.8 | Strong math reasoning |
| MMStar | 70.8 | Comprehensive perception |

### Why Qwen2.5-VL Became the "Foundation Model"

Reasons why a large number of follow-up works adopt Qwen2.5-VL as their backbone:
1. Full model weights are open-source under Apache 2.0
2. The Qwen2.5 LLM backbone has strong language capability, making RLVR easy to converge on top of it
3. Native dynamic resolution support, well-suited for downstream tasks requiring high-resolution input
4. The 3B/7B small models outperform competitors at the same scale, suitable for resource-constrained research

---

## II. Qwen3-VL

**Release**: arXiv:2511.21631, November 2025

### Improvements over Qwen2.5-VL

- Stronger reasoning capability (based on the Qwen3 LLM backbone, pre-trained on 36T tokens)
- Hybrid thinking mode: `/think` (long reasoning chain) and `/no_think` (direct answer) are switchable
- Supports 119 languages
- Enhanced generation capabilities

**Note**: Full technical report details for Qwen3-VL are in arXiv:2511.21631; further reading is recommended.

---

## III. Key Citations

```bibtex
@article{bai2025qwen2vl,
  title={Qwen2.5-VL Technical Report},
  author={Qwen Team},
  journal={arXiv preprint arXiv:2502.13923},
  year={2025}
}

@article{qwen3vl2025,
  title={Qwen3-VL Technical Report},
  author={Qwen Team},
  journal={arXiv preprint arXiv:2511.21631},
  year={2025}
}
```

---

## IV. Architecture Comparison with InternVL3

| Dimension | Qwen2.5-VL | InternVL3 |
|---|---|---|
| ViT Origin | Trained from scratch (从零训练) | Pre-trained InternViT |
| Attention Strategy | Window + Full hybrid | Standard Full Attention |
| Position Encoding | 2D-RoPE + MRoPE | V2PE (small increments) |
| Visual Compression | MLP merger (local grouping) | MLP projector |
| Video Support | Native (Dynamic FPS) | Supported but not a core design focus |
| Pre-training Paradigm | Two-stage (text LLM first) | Native multimodal |
| Language Backbone | Qwen2.5 | Qwen2.5 |

**Conclusion**: Both share the same language backbone; the visual encoding strategy is the core difference. Qwen2.5-VL has a more complete efficiency design (Window Attention) and temporal understanding; InternVL3 adopts a more aggressive pre-training paradigm with better language capability preservation.

---

*Sources: arXiv:2502.13923, arXiv:2511.21631, debuggercafe.com/qwen2-5-vl*
