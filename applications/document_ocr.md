# Document Understanding and OCR in VLMs

> Covers text-rich image comprehension, document/table/chart parsing, OCR benchmarks, and the interplay between visual resolution and recognition accuracy.

---

## 1. Why Document Understanding Is a Critical VLM Application

Document understanding sits at the intersection of vision and language -- dense textual content must be accurately perceived and semantically interpreted. Unlike natural image VQA where coarse visual features often suffice, document tasks demand pixel-level fidelity: a single misread digit in a financial table or a missed subscript in a chemical formula can invalidate downstream reasoning.

Key real-world use cases include: invoice and receipt parsing, scientific paper comprehension, form filling automation, chart-to-data extraction, and handwritten document digitization. The economic value of these applications makes document OCR one of the highest-impact deployment scenarios for VLMs today.

---

## 2. Core Challenges

### 2.1 High-Resolution Requirement

Small text (6--8pt fonts), dense layouts, and fine-grained symbols require high effective input resolution. Standard 224x224 or even 448x448 encoding loses critical information for document images.

| Content Type | Min Effective Resolution | Failure Mode at Low Res |
|---|---|---|
| Printed body text | ~768px per page edge | Character confusion (e.g., "rn" vs "m") |
| Table cell values | ~1024px | Misaligned cell-value mapping |
| Footnotes / superscripts | ~1440px | Complete omission |
| Dense financial tables | ~2048px | Garbled numeric sequences |

### 2.2 Layout Understanding

Documents contain multi-column text, nested tables, headers/footers, sidebars, and captions that interleave with body content. Models must implicitly reconstruct reading order -- a non-trivial spatial reasoning task. Table structure recognition (row/column spans, merged cells) remains particularly challenging.

### 2.3 Chart and Figure Comprehension

Charts require joint understanding of visual encoding (bar height, line slope, pie angle) and textual elements (axis labels, legends, titles). This demands both precise OCR and geometric reasoning, which are addressed by benchmarks like ChartQA and CharXiv.

### 2.4 Interaction with Visual Token Compression

> **Cross-reference**: See [`visual_encoding.md`](../perception/visual_encoding.md) -- OCR performance is highly sensitive to token compression.

A fundamental tension exists: visual token compression improves inference efficiency but degrades OCR accuracy. Research shows that for OCR-heavy tasks, the number of visual tokens predominantly dictates performance, unlike visual reasoning tasks where a very small number of tokens can suffice. DeepSeek-OCR reports 97% precision at <10x compression but only ~60% at 20x compression, illustrating the steep accuracy cliff.

---

## 3. Key Models and Approaches

### 3.1 DeepSeek-OCR Series

DeepSeek-OCR (Oct 2025) introduces **Contexts Optical Compression** (COC) -- an end-to-end approach that compresses text-heavy document images into compact visual tokens, then decodes with a language model.

| Component | Design |
|---|---|
| Encoder (local) | Window attention (SAM-based) for local perception |
| Compressor | 2-layer convolution for 16x token downsampling |
| Encoder (global) | Dense global attention (CLIP-based) for visual knowledge aggregation |
| Decoder | DeepSeek 3B MoE (~570M active params per token) |

The model achieves ~97% OCR precision at moderate compression and can process 200K+ pages/day on a single A100-40GB. DeepSeek-OCR2 (Jan 2026) further extends these capabilities with improved multi-format parsing (HTML tables, SMILES, LaTeX).

### 3.2 Qwen2.5-VL Document Capabilities

Qwen2.5-VL employs a three-stage training pipeline with explicit **fine-grained perception pre-training** (精细感知预训练):

1. **Stage 1**: Vision encoder + adapter training on 1.4B image-text pairs (LLM frozen)
2. **Stage 2**: Multi-task pre-training (all params unfrozen) on fine-grained annotations -- OCR, VQA, grounding, captioning -- with increased resolution up to 448x448
3. **Stage 3**: Full-parameter training on broader data incorporating documents, charts, and structured extraction

Qwen2.5-VL-72B leads the DocVQA leaderboard with a score of 96.4, and the Qwen3-VL-235B tops OCRBench at 920.

### 3.3 InternVL3: OCR Auxiliary Data in Native Pre-training

InternVL3 adopts a **native multimodal pre-training** paradigm (原生多模态预训练) that jointly trains on multimodal and pure-text data in a single stage, avoiding the modality alignment problems of conventional multi-stage pipelines. OCR data is included as a first-class pre-training category alongside captioning, math, charts, and knowledge grounding.

Key results: InternVL3-78B achieves **OCRBench 906** and VCR scores of 96.0/98.6. The Variable Visual Position Encoding (V2PE) from the InternVL series also benefits document tasks by allowing high-resolution images without exceeding the LLM's effective position range.

### 3.4 TextMonkey, DocOwl, UReader Lineage

This family represents the evolution of **OCR-free document understanding** (无需外部OCR的文档理解):

| Model | Year | Key Contribution |
|---|---|---|
| **UReader** | 2023 | Shape-adaptive cropping for high-res processing with frozen low-res encoder |
| **mPLUG-DocOwl** | 2023 | Instruction-following datasets for text-rich image comprehension |
| **DocOwl 1.5** | 2024 | Structure-aware parsing + multi-grained text localization across documents, tables, charts |
| **TextMonkey** | 2024 | Shifted Window Attention with zero-init for cross-window context in dense documents |

TextMonkey's sliding window approach is particularly relevant: it splits high-resolution images into window patches and builds cross-window connections, addressing the context fragmentation problem that plagues naive image-slicing strategies.

### 3.5 GOT (General OCR Theory)

GOT (Sep 2024) proposes a unified end-to-end OCR-2.0 model with only 580M parameters:

- **Encoder**: VitDet-based, processes 1024x1024 input into 256 visual tokens
- **Bridge**: Linear projection (1024 to 768 dims)
- **Decoder**: Qwen-0.5B, trained with extensive OCR-2.0 knowledge

GOT supports multi-format output (plain text, Markdown, TikZ, SMILES, kern) and handles scene text, documents, formulas, and musical scores within a single architecture. Its compact size makes it attractive for edge deployment.

---

## 4. Architecture Considerations

### 4.1 High-Resolution Encoding vs. Efficiency

The core trade-off: more visual tokens improve OCR fidelity but increase LLM prefill cost quadratically.

| Strategy | Approach | Trade-off |
|---|---|---|
| Dynamic resolution (Qwen2.5-VL) | Window attention ViT, O(n) complexity | Good balance; requires careful window design |
| Native resolution (DeepSeek-OCR) | Process at original size, compress tokens | Preserves detail; compression ratio limits accuracy |
| Adaptive cropping (UReader) | Crop into sub-images, process independently | Simple; loses cross-region context |
| Sub-image stitching (TextMonkey) | Sliding window + cross-window attention | Recovers context; added complexity |

### 4.2 Token-Level vs. Region-Level Text Recognition

- **Token-level**: Model outputs text character-by-character, relying on autoregressive decoding. Used by GOT, DeepSeek-OCR. Higher accuracy but sequential.
- **Region-level**: Model identifies text regions and extracts content per region. Used by DocOwl 1.5's structure-aware parsing. Better for layout preservation but may miss fine details.

### 4.3 Layout-Aware Position Encoding

Standard 1D position encoding loses spatial structure. Approaches include:
- **2D positional embeddings**: Encode (row, col) position of each patch
- **V2PE** (InternVL3): Variable position increments for visual tokens to avoid exceeding LLM position range at high resolution
- **RoPE-2D** (Qwen2.5-VL): Extends rotary position embedding to 2D for native spatial awareness

---

## 5. Key Benchmarks

| Benchmark | Focus | Scale | Top VLM Scores (2025--2026) |
|---|---|---|---|
| **OCRBench** | General OCR capabilities (text recognition, formula, table) | 1,000 samples | Qwen3-VL-235B: 920; InternVL3-78B: 906 |
| **OCRBench v2** | Extended bilingual OCR with 31 scenarios | 10,000 QA pairs | Updated quarterly; adds text spotting + element parsing |
| **DocVQA** | Document visual question answering | 50K questions / 12K images | Qwen2.5-VL-72B: 96.4 |
| **ChartQA** | Chart comprehension and data reasoning | 36K questions / 10K charts | Qianfan-OCR: 88.1 |
| **TextVQA** | Scene text reading in natural images | 45K questions | Tests short, sparse text in the wild |
| **AI2D** | Science diagram understanding | 15K questions / 5K diagrams | Multiple-choice; tests diagrammatic reasoning |
| **InfoVQA** | Infographic comprehension | ~30K questions | Dense visual-textual layouts |
| **TabFact** | Table-based fact verification | 118K statements / 16K tables | Binary entailment; tests structured reasoning |

A notable finding from OCRBench v2: while models perform well on basic text recognition, most score below 50% on text spotting and element parsing, revealing significant gaps in precise localization.

---

## 6. Open Questions

**Multilingual OCR** (多语言OCR): Most benchmarks and training data are English-centric or bilingual (English + Chinese). Languages with complex scripts (Arabic, Thai, Devanagari) or rare writing systems remain under-explored. OCRBench v2 begins to address this with bilingual evaluation, but broader multilingual coverage is needed.

**Handwriting Recognition** (手写体识别): Handwritten text introduces high variability in stroke style, spacing, and legibility. Current VLMs trained primarily on printed/digital text show significant degradation on handwritten inputs, especially cursive scripts.

**Degraded Document Quality**: Real-world documents suffer from noise, blur, fading, stains, and low-resolution scanning. Robustness to these degradations is rarely benchmarked but critical for practical deployment in archival digitization and legacy document processing.

**Structured Output Fidelity**: Converting complex tables and forms into structured formats (HTML, JSON, CSV) with correct cell merging, row/column spans, and hierarchical nesting remains error-prone. End-to-end accuracy for complex table reconstruction lags behind plain text OCR.

**Long Document Understanding**: Most current models process single pages. Multi-page document comprehension -- maintaining context across pages, cross-referencing figures and tables -- is an emerging frontier with few established benchmarks.
