# Video Understanding in Vision-Language Models

> From static frames to temporal reasoning: covers temporal encoding, key models, long video challenges, and benchmarks. References Qwen2.5-VL (arXiv:2502.13923), LLaVA-OneVision (arXiv:2408.03326), InternVideo2.5 (arXiv:2501.12386), Video-MME (CVPR 2025).

---

## 1. Why Video Understanding Matters

Image-only VLMs treat the world as a collection of snapshots. Video understanding introduces **temporal dynamics** -- action sequences, causal relationships, state changes, and event timing -- none of which can be recovered from a single frame.

| Capability | Image VLM | Video VLM |
|---|---|---|
| Object recognition | Yes | Yes |
| Spatial relations | Yes | Yes |
| Action recognition | Limited (pose heuristics) | Native |
| Temporal ordering | No | Yes |
| Causal reasoning | Weak | Possible with CoT |
| Event localization | No | Yes (timestamp grounding) |
| Audio-visual alignment | No | Emerging |

The transition from image to video capability requires solving two core problems: (1) **temporal encoding** -- how to represent the time axis, and (2) **token efficiency** -- video generates 10-100x more visual tokens than a single image.

---

## 2. Temporal Encoding Approaches

### 2.1 MRoPE: Multi-dimensional Rotary Position Encoding (Qwen2.5-VL)

Qwen2-VL introduced MRoPE (Multimodal Rotary Position Embedding) with three dimensions: temporal, height, and width. Qwen2.5-VL upgraded MRoPE by aligning the temporal dimension to **absolute time** rather than frame index.

```
MRoPE Dimensions (Qwen2.5-VL)
================================================
         Temporal           Height      Width
         (aligned to        (spatial    (spatial
          absolute time)     row)        col)
            |                  |           |
   frame_0  t=0.0s         h_0..h_n    w_0..w_n
   frame_1  t=0.5s         h_0..h_n    w_0..w_n
   frame_2  t=1.0s         h_0..h_n    w_0..w_n
      ...
================================================
Result: model learns both temporal order AND playback speed.
        Enables second-level event localization.
```

Key improvement: in Qwen2-VL, temporal IDs were tied to frame count, ignoring actual timing. Qwen2.5-VL uses real timestamps, enabling the model to perceive speed and duration natively.

### 2.2 Frame Sampling Strategies

| Strategy | Description | Pros | Cons |
|---|---|---|---|
| Uniform sampling | Extract N frames at equal intervals | Simple, predictable token budget | Misses fast events, wastes budget on static scenes |
| Dynamic FPS | Sample proportional to content change rate | Better coverage of action-dense segments | Requires pre-analysis or learned policy |
| Keyframe extraction | Detect scene changes / shot boundaries | Efficient for edited content | Fails on continuous single-shot video |
| Native dynamic FPS (Qwen2.5-VL) | Model processes all frames at native FPS with absolute time encoding | No information loss from sampling | High token cost for long videos |

### 2.3 Video Tokenization Paradigms

```
Paradigm A: Video as Multi-Image Sequence (LLaVA-OneVision)
============================================================
  frame_0 --> ViT --> [v_0, v_1, ..., v_195]  (196 tokens/frame after pooling)
  frame_1 --> ViT --> [v_0, v_1, ..., v_195]
  ...
  frame_N --> ViT --> [v_0, v_1, ..., v_195]
  Concatenate --> LLM
  Total: N * 196 tokens

Paradigm B: Native Video Tokens (VideoLLaMA 2, InternVideo2.5)
============================================================
  frames --> ViT --> spatial features
         --> STC (3D Conv / temporal attention) --> spatiotemporal features
         --> Compressor --> reduced token sequence
  Total: significantly fewer tokens via temporal aggregation
```

Paradigm A is simpler but scales poorly. Paradigm B introduces temporal modeling before the LLM, reducing token count while preserving motion information.

---

## 3. Key Models for Video Understanding

| Model | Org | Video Approach | Temporal Encoding | VideoMME (w/ subs) |
|---|---|---|---|---|
| Qwen2.5-VL-72B | Alibaba | Native dynamic FPS | MRoPE (abs. time) | ~73 |
| LLaVA-OneVision | LLaVA Team | Multi-image sequence (196 tok/frame) | Positional IDs per frame | ~58 |
| InternVideo2.5 | Shanghai AI Lab | Hierarchical token compression (HiCo) | Temporal attention + LRC | ~72 |
| VideoLLaMA 2 | DAMO Academy | STC connector (3D Conv) | Spatial-temporal aggregation | ~47 |
| Video-ChatGPT | MBZUAI | CLIP avg pooling (spatial + temporal) | Frame averaging | ~38 |
| Gemini 2.5 Pro | Google | Native multimodal (proprietary) | Unknown (proprietary) | ~84.8 |

### 3.1 Qwen2.5-VL (Alibaba, Jan 2025)

- Sizes: 3B / 7B / 72B parameters
- Processes hour-scale video at native resolution and FPS
- MRoPE absolute time alignment enables temporal grounding (pinpointing event timestamps)
- Window attention ViT for efficient spatial encoding (see `visual_encoding.md`)

### 3.2 LLaVA-OneVision (Aug 2024)

- First single model pushing boundaries across single-image, multi-image, and video
- SigLIP encoder + Qwen2 backbone; anyres-9 for images, 196-token pooling per frame for video
- Task transfer: image capabilities transfer to video via multi-image training stage
- Simpler architecture but limited by linear token growth with frame count

### 3.3 InternVideo2.5 (Shanghai AI Lab, Jan 2025)

- Built on InternVL2.5 with Long and Rich Context (LRC) modeling
- Hierarchical token compression (HiCo): compresses video tokens across temporal hierarchy
- Enables 6x longer video input compared to base model
- Exceeds GPT-4o on MVBench (75.7 vs 64.6) for short-video spatiotemporal understanding

### 3.4 Heritage: Video-ChatGPT and VideoLLaMA

Video-ChatGPT (ACL 2024) pioneered the LLaVA-style approach for video: CLIP-L/14 encoder with dual averaging (spatial and temporal dimensions) projected through a linear layer to LLM. Simple but effective baseline.

VideoLLaMA 2 advanced this with a Spatial-Temporal Connector (STC) using RegStage blocks for spatial interaction and 3D convolution for spatiotemporal aggregation, achieving better motion understanding.

---

## 4. Long Video Understanding

### 4.1 The Token Explosion Problem

```
Video Duration    Frames (2 FPS)    Tokens (196/frame)    Tokens (1024/frame)
---------------------------------------------------------------------------
30 seconds        60                11,760                 61,440
5 minutes         600               117,600                614,400
1 hour            7,200             1,411,200              7,372,800
```

Even at a modest 2 FPS with aggressive pooling, an hour-long video produces over 1M visual tokens -- far exceeding most LLM context windows (128K-1M tokens).

### 4.2 Compression and Memory Strategies

| Strategy | Example | Compression Ratio | Trade-off |
|---|---|---|---|
| Spatial pooling | LLaVA-OneVision (avg pool to 196) | ~5x per frame | Loses fine spatial detail |
| Temporal aggregation | VideoLLaMA 2 STC (3D Conv) | ~4x temporal | Loses rapid action detail |
| Hierarchical compression | InternVideo2.5 HiCo | ~6x overall | Multi-level; complex training |
| Token merging / pruning | Adapted from ToMe | Variable | Content-dependent quality |
| Streaming + memory bank | Emerging approaches | Constant memory | May miss cross-segment dependencies |

### 4.3 Streaming vs. Offline Processing

- **Offline**: entire video available; global attention possible; higher quality but impractical for real-time
- **Streaming**: process frames as they arrive; constant memory budget; required for interactive applications like VITA-1.5 (real-time vision-speech interaction, Tencent)
- **Hybrid**: pre-index keyframes offline, then answer queries by retrieving relevant segments

---

## 5. Video Chain-of-Thought Reasoning

Video CoT extends multimodal chain-of-thought (see `reasoning.md`) to the temporal domain. The model must reason across frames to answer questions like "Why did the person stop running?" or "What will happen next?"

Key challenges specific to video CoT:
- **Temporal reference resolution**: CoT steps must ground to specific time intervals
- **Multi-event tracking**: reasoning about interactions between concurrent events
- **Counterfactual temporal reasoning**: "What would have happened if X occurred earlier?"

Emerging approaches include frame-level rationale generation (describing each keyframe before synthesizing) and temporal MCTS for search over event interpretations. RLVR techniques from image reasoning (e.g., VLM-R1 style reward shaping) are being adapted for video QA tasks.

---

## 6. Key Benchmarks

| Benchmark | Videos | QA Pairs | Focus | Venue |
|---|---|---|---|---|
| Video-MME | 900 | 2,700 | Comprehensive eval (short/medium/long) | CVPR 2025 |
| MVBench | 3,641 | 4,000 | 20 temporal tasks (action, attribute change) | -- |
| LongVideoBench | 3,763 | 6,678 | Hour-scale QA with subtitles | -- |
| EgoSchema | 5,063 | 5,063 | Egocentric (first-person) long-form QA | -- |
| MLVU | 1,730 | 3,102 | Multi-task long video (3 min to 2 hr) | CVPR 2025 |
| VidHalluc | 5,002 | 9,295 | Temporal hallucination evaluation | CVPR 2025 |

**Video-MME** has become the de facto standard, used by Gemini, GPT-4o/4.1, and open-source models alike. It spans short (<2 min), medium (4-15 min), and long (30-60 min) videos across 30 categories with optional subtitle input.

**MLVU** specifically targets long video (3 min to 2 hours) with 9 distinct task types. Even GPT-4o only reaches ~64.6% on multi-choice tasks, highlighting the difficulty of long-form temporal understanding.

---

## 7. Open Questions

### 7.1 Temporal Hallucination (Shijue Huanjue, 时序幻觉)

Video-LLMs frequently hallucinate temporal ordering, inserting events that never occurred or misplacing events in time. VidHalluc (CVPR 2025) evaluates this across three dimensions: action hallucination, temporal sequence hallucination, and scene transition hallucination. Research identifies **Temporal Attention Collapse** -- attention collapsing onto a single frame -- as a root cause (see also `hallucination.md`).

### 7.2 Real-Time Understanding

Most video VLMs operate offline on pre-recorded clips. Real-time streaming understanding requires constant-memory architectures and sub-second latency. VITA-1.5 (Tencent) targets GPT-4o-level real-time vision-speech interaction, but the gap to true real-time comprehension of complex scenes remains large.

### 7.3 Audio-Visual Alignment (Shiyin Duiqi, 视音对齐)

Current video VLMs are overwhelmingly vision-text only. Integrating audio (speech, environmental sounds, music) is critical for full video understanding. VideoLLaMA 2 includes audio branches, and Gemini processes audio natively, but open-source audio-visual-language integration remains immature.

### 7.4 Temporal Grounding Granularity

While Qwen2.5-VL achieves second-level grounding, many tasks require frame-level precision (e.g., action boundary detection in sports). Bridging coarse QA-style understanding and fine-grained temporal grounding remains an active research frontier.

### 7.5 Efficiency vs. Fidelity

The fundamental tension: long videos demand aggressive compression, but compression destroys the fine-grained temporal signal needed for detailed reasoning. Adaptive, query-aware compression (only retain tokens relevant to the question) is a promising but largely unsolved direction.
