# Visual Encoding and Token Compression

> Covers visual token count, compression strategies, positional encoding design, and efficiency-performance trade-offs.

---

## 1. Problem Background

The inference cost bottleneck of VLMs: the number of visual tokens typically far exceeds that of text tokens.

| Image Scale | Typical Token Count |
|---|---|
| 224×224 | ~256 tokens |
| 448×448 | ~1024 tokens |
| High resolution (dynamic slice) | 2,000–10,000 tokens |
| Video (64 frames) | 16,000–65,000 tokens |

The O(n²) complexity of LLM attention makes long visual sequences extremely costly, making this the core target for efficiency optimization.

---

## 2. Visual Encoder Design

### 2.1 Standard ViT + Global Attention (InternViT)

The InternVL series uses InternViT-6B (448px) + standard full attention.
Pros: high feature quality. Cons: O(n²) cost is significant at high resolution.

### 2.2 Window Attention ViT (Qwen2.5-VL)

**Design**: Most ViT layers use local window attention, with a few layers retaining global attention.

```
Local window layers: each patch only interacts with patches within the same window → O(n)
Global attention layers: preserve cross-region perception capability (sparse, few layers)
```

**Effect**: Computational complexity drops from O(n²) to approximately O(n), which is especially critical for long videos and high-resolution images.

### 2.3 V2PE (Variable Visual Position Encoding, InternVL3)

**Problem**: Traditional RoPE uses the same uniform +1 position increment for visual tokens as for text tokens. High-resolution images produce extremely large position indices that exceed the LLM's effective processing range.

**V2PE Design**: Uses smaller, flexible position increments (configurable) for visual tokens:

```
Text tokens:    pos_i = pos_{i-1} + 1
Visual tokens:  pos_i = pos_{i-1} + δ,  δ << 1 (e.g., 1/4 or 1/8)
```

**Effect**: The same visual content occupies a smaller positional space, allowing more images to be processed within the same context window.

### 2.4 2D-RoPE and MRoPE (Qwen2.5-VL)

**2D-RoPE**: Extends positional encoding in the ViT to two dimensions (row, column), natively perceiving the spatial structure of images, replacing positional encoding after 1D flattening.

**MRoPE** (Multimodal RoPE): Adds an independent rotary positional encoding along the temporal dimension for video, supporting second-level timestamp localization.

---

## 3. Visual Token Compression Strategies

### 3.1 MLP Merger (Qwen2.5-VL Approach)

**Design**: Groups spatially adjacent patches (e.g., 2×2), concatenates them, and projects through a two-layer MLP into the LLM embedding dimension.

```
Original patches: [p1, p2, p3, p4]  (2×2 neighborhood)
→ concat: [p1 ‖ p2 ‖ p3 ‖ p4]
→ MLP: → 1 token (4:1 compression)
```

**Characteristics**: Preserves spatial relationships (neighborhood patch aggregation), no information loss (non-selective discarding), computationally lightweight.

### 3.2 Visual Resolution Router (ViR, InternVL3.5)

**Design**: Dynamically routes each patch to different compression rates based on its semantic richness.

```
High semantic density patches (e.g., text, fine details) → retain more tokens (256 tokens/patch group)
Low semantic density patches (e.g., background, sky) → aggressive compression (64 tokens/patch group)
```

**Implementation**: A lightweight router module (Router Network) takes patch features as input and outputs a compression rate choice.

**Effect**: Overall visual token count reduced by up to 50%, with nearly no performance loss (ensured through ViCO alignment).

**ViCO (Visual Consistency Learning)**: An additional training stage that forces the model to produce consistent responses across different compression rates, making the model "aware" that it is seeing a compressed version.

### 3.3 Dynamic-LLaVA (ICLR 2025)

**Design**: Dynamic Vision-Language Context Sparsification.

```
Predict the importance score of each visual token for the current question
→ Low-importance tokens are progressively dropped across LLM layers
→ Computation varies dynamically with question difficulty and image content
```

**Difference from ViR**: ViR compresses at the visual encoding stage; Dynamic-LLaVA dynamically sparsifies during LLM forward propagation.

### 3.4 LaViT: Dynamic Visual Tokenization

**Design**: Dynamically determines the number of tokens per image based on content complexity (selector + merger modules).

```
Complex regions (faces, text, edges) → more tokens
Simple regions (background, solid colors) → merged into fewer tokens
```

**Characteristics**: Adaptive token count rather than a fixed compression ratio.

---

## 4. KV Cache Compression (Inference Stage)

Key papers from xlite-dev/Awesome-LLM-Inference:

### 4.1 DynamicKV

Task-aware adaptive KV cache compression that adjusts the compression strategy based on task type (generation vs. retrieval).

### 4.2 LOOK-M

Look-Once Optimization: Designed specifically for multimodal long-context inference; performs a one-time optimization of the KV cache for visual tokens and then reuses it.

### 4.3 MInference (Microsoft)

Dynamic sparse attention to accelerate the pre-filling stage, with significant effects on long-context LLM/VLM (no fine-tuning required).

### 4.4 Inference-Time Hyper-Scaling (NVIDIA)

Combines KV cache compression with test-time scaling: achieves larger Best-of-N sampling scales under limited memory.

---

## 5. DvD (Decoupled Vision-Language Deployment, InternVL3.5)

**Design**: The ViT and LLM are placed on separate GPUs.

```
GPU-0: InternViT (visual encoding)
GPU-1..n: Qwen LLM (language generation)

Communication: Encoded visual tokens are transmitted to the LLM via inter-GPU communication
Benefit: Both computations run in parallel, maximizing GPU utilization
```

**Combined with ViR**: DvD + ViR achieves 4.05× inference speedup (vs. InternVL3).

---

## 6. Efficiency-Performance Trade-off Comparison

| Method | Compression Stage | Compression Ratio | Adaptive | Representative Work |
|---|---|---|---|---|
| MLP Merger | After visual encoding | Fixed 4:1 | No | Qwen2.5-VL |
| ViR | After visual encoding | Dynamic 4:1–16:1 | Yes (per patch) | InternVL3.5 |
| Dynamic-LLaVA | Between LLM layers | Dynamic | Yes (per question) | ICLR 2025 |
| LaViT | Visual tokenization | Dynamic | Yes (per content) | Standalone work |
| KV Cache | Inference time | Dynamic | Yes (per layer) | MInference, etc. |

---

## 7. Open Questions

1. **Pareto optimality between perceptual quality and token count**: For which types of tasks, how many tokens are sufficient? Systematic studies are currently lacking.
2. **Impact of compression on OCR / fine-grained document understanding**: Text regions are highly dependent on token precision; excessive compression can severely damage OCR performance.
3. **Cross-resolution consistency**: ViCO is the current solution, but its generalization to OOD resolutions remains to be validated.

---

## 8. Native Multimodal Tokenizers

As unified understanding-generation models emerge (see [`unified_models.md`](../unified_generation/unified_models.md)), the visual encoder must serve both perception and generation — creating new demands on tokenizer design.

### 8.1 VQ-VAE Based Discrete Tokenizers

VQ-VAE style tokenizers quantize continuous visual features into a finite codebook of discrete tokens, enabling autoregressive image generation within the same vocabulary as text.

- **MAGVIT-v2**: A high-fidelity video/image tokenizer using lookup-free quantization (LFQ). Achieves strong reconstruction quality while keeping the codebook utilization high, making it practical for large-scale autoregressive training.
- **LlamaGen tokenizer**: Adapts VQGAN-style tokenization specifically for LLM-based image generation pipelines, aligning the discrete visual vocabulary with the LLM's token embedding space.

### 8.2 SigLIP-2: Next-Generation Semantic Encoder

SigLIP-2 extends the original SigLIP with improved training recipes and multi-resolution support. It provides stronger visual features for understanding tasks while maintaining efficient patchification, making it the go-to semantic encoder for recent VLMs.

### 8.3 The Semantic vs. Generative Tension

Semantic encoders (SigLIP, InternViT) optimize for high-level feature extraction — ideal for VQA, captioning, and reasoning. Generative tokenizers (VQ-VAE, MAGVIT-v2) optimize for pixel-faithful reconstruction — essential for image generation. These two objectives conflict: compression that helps understanding often destroys generation quality, and vice versa.

**Janus's dual-pathway solution**: Janus decouples the two pathways entirely — a SigLIP encoder handles understanding while a VQ-VAE tokenizer handles generation. This avoids forcing a single encoder to serve both roles and achieves strong performance on both tasks simultaneously.

---

## 9. Visual Encoding for Document/OCR Tasks

Document understanding and OCR represent a uniquely challenging domain for visual encoding. For detailed coverage of OCR-specific architectures and benchmarks, see [`document_ocr.md`](../applications/document_ocr.md).

### 9.1 Why OCR Is Sensitive to Visual Token Compression

Text regions contain extremely high information density per pixel. Unlike natural images where adjacent patches share redundant semantic content, each character glyph is visually distinct and small. Aggressive token compression (merging, downsampling, or pruning) can destroy individual characters, leading to catastrophic OCR failures even when general VQA performance remains intact.

### 9.2 DeepSeek-OCR: Chain-of-Compression (COC)

DeepSeek-OCR introduces COC (Chain-of-Compression), a progressive compression strategy that first extracts text-aware features at full resolution and then compresses them in a content-dependent chain. Each compression step is conditioned on the recognized text so far, ensuring that text-bearing regions retain sufficient detail while background regions are aggressively reduced.

### 9.3 Best Practices for Document-Heavy Workloads

- **Preserve high resolution for text-heavy regions**: Use dynamic tiling or adaptive resolution routing (similar to ViR) to allocate more tokens to text-dense areas.
- **Avoid uniform compression**: Fixed-ratio mergers (e.g., 4:1 MLP Merger) are suboptimal for documents; prefer content-aware strategies that distinguish text from figures and whitespace.
- **Evaluate on OCR-specific benchmarks**: General VQA metrics do not capture OCR regression — always validate on OCRBench, DocVQA, or similar benchmarks when modifying the visual encoding pipeline.

---

*Sources: arXiv:2504.10479, arXiv:2508.18265, arXiv:2502.13923, xlite-dev/Awesome-LLM-Inference, arXiv:2410.13848 (Janus), arXiv:2310.05737 (MAGVIT-v2), arXiv:2502.11089 (DeepSeek-OCR), arXiv:2502.14397 (SigLIP-2)*
