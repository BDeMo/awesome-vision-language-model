# Awesome VLM Research — Personal Knowledge Base

> A systematic compilation based on top-venue papers (2025-2026), technical reports, and GitHub Awesome lists.  
> Continuously updated, covering **Foundation Models / Unified Generation / Training & Alignment / Reasoning / Perception & Efficiency / Reliability & Safety / Applications / Evaluation**.

---

## Directory Structure

```
awesome-vision-language-model/
├── README.md                           ← This file: navigation overview
│
├── foundation_models/                  ← Model deep dives
│   ├── internvl.md                     ← InternVL3 / InternVL3.5
│   ├── qwen_vl.md                      ← Qwen2.5-VL / Qwen3-VL
│   ├── llava_family.md                 ← LLaVA-OneVision / LLaVA-Next / LLaVA-CoT
│   ├── deepseek_vl.md                  ← DeepSeek-VL2 / DeepSeek-OCR
│   ├── gemini.md                       ← Gemini 2.0 Flash / 2.5 Pro / 2.5 Flash
│   ├── gpt_vision.md                   ← GPT-4o / GPT-5
│   └── other_notable.md                ← Cambrian-1, Molmo, MiniCPM-o, GLM, STEP3-VL, etc.
│
├── unified_generation/                 ← Unified understanding-generation models
│   └── unified_models.md               ← Janus, Show-o, Emu3, BLIP3-o taxonomy
│
├── training/                           ← Training paradigms & data
│   ├── post_training.md                ← SFT → MPO → RLVR → TTS pipeline
│   └── data_scaling.md                 ← Data curation, synthetic data, curriculum learning
│
├── reasoning/                          ← Multimodal reasoning
│   └── reasoning.md                    ← MCoT, RLVR, R1-style, VTool-R1, TTS methods
│
├── perception/                         ← Visual encoding & efficiency
│   ├── visual_encoding.md              ← Token compression, ViR, DvD, KV cache
│   └── long_context_multimodal.md      ← V2PE, MRoPE, multi-image, long video
│
├── reliability/                        ← Hallucination & safety
│   ├── hallucination.md                ← Root causes, mitigation, reward models
│   └── safety_alignment.md             ← Multimodal attacks, defenses, red-teaming
│
├── applications/                       ← Domain-specific applications
│   ├── embodied.md                     ← VLA, robotic manipulation, navigation
│   ├── agentic_vlm.md                  ← GUI agents, web agents, computer use
│   ├── document_ocr.md                 ← Document understanding, OCR, charts
│   └── video_understanding.md          ← Temporal encoding, long video, benchmarks
│
├── evaluation/                         ← Benchmarks & leaderboards
│   └── leaderboard.md                  ← SOTA numbers across all dimensions
│
├── reading_notes/                      ← Paper reading notes
│   ├── template.md                     ← Note template
│   ├── 2025-01_Janus-Pro.md
│   ├── 2025-02_Qwen25-VL.md
│   ├── 2025-03_R1-Zero-Aha-Moment.md
│   ├── 2025-03_VLM-R1.md
│   ├── 2025-04_InternVL3.md
│   ├── 2025-05_BLIP3-o.md
│   ├── 2025-05_Unified-Survey.md
│   ├── 2025-08_InternVL35.md
│   ├── 2025-11_PEARL.md
│   └── 2026-01_VLM4VLA.md
│
├── scripts/
│   └── fetch_paper.sh                  ← Quick arXiv abstract fetcher
└── awesome_lists.md                    ← Index of all Awesome lists
```

---

## Quick Navigation

### Foundation Models

| Question | Where to Read |
|---|---|
| Open-source SOTA architecture and training recipe | [`foundation_models/internvl.md`](foundation_models/internvl.md) |
| Most widely adopted research backbone | [`foundation_models/qwen_vl.md`](foundation_models/qwen_vl.md) |
| Canonical open-source VLM family tree | [`foundation_models/llava_family.md`](foundation_models/llava_family.md) |
| MoE-based VLM design philosophy | [`foundation_models/deepseek_vl.md`](foundation_models/deepseek_vl.md) |
| Proprietary frontier (Gemini) | [`foundation_models/gemini.md`](foundation_models/gemini.md) |
| Evaluation ceiling (GPT-4o/5) | [`foundation_models/gpt_vision.md`](foundation_models/gpt_vision.md) |
| Quick reference for 10+ other models | [`foundation_models/other_notable.md`](foundation_models/other_notable.md) |

### Unified Generation-Understanding

| Question | Where to Read |
|---|---|
| Architecture taxonomy (AR / AR+Diffusion / Latent) | [`unified_generation/unified_models.md`](unified_generation/unified_models.md) |

### Training & Alignment

| Question | Where to Read |
|---|---|
| SFT → MPO → RLVR → TTS pipeline and pitfalls | [`training/post_training.md`](training/post_training.md) |
| Data curation, synthetic data, and scaling laws | [`training/data_scaling.md`](training/data_scaling.md) |

### Reasoning

| Question | Where to Read |
|---|---|
| MCoT taxonomy, R1-style VLMs, VTool-R1, TTS methods | [`reasoning/reasoning.md`](reasoning/reasoning.md) |

### Perception & Efficiency

| Question | Where to Read |
|---|---|
| Visual token compression and trade-offs | [`perception/visual_encoding.md`](perception/visual_encoding.md) |
| Long-context multimodal: V2PE, MRoPE, KV cache | [`perception/long_context_multimodal.md`](perception/long_context_multimodal.md) |

### Reliability & Safety

| Question | Where to Read |
|---|---|
| Hallucination root causes and mitigation | [`reliability/hallucination.md`](reliability/hallucination.md) |
| Multimodal safety, attacks, and defenses | [`reliability/safety_alignment.md`](reliability/safety_alignment.md) |

### Applications

| Question | Where to Read |
|---|---|
| VLM for robotics / Embodied AI / VLA | [`applications/embodied.md`](applications/embodied.md) |
| GUI agents, web agents, computer use | [`applications/agentic_vlm.md`](applications/agentic_vlm.md) |
| Document understanding and OCR | [`applications/document_ocr.md`](applications/document_ocr.md) |
| Video understanding and temporal reasoning | [`applications/video_understanding.md`](applications/video_understanding.md) |

### Evaluation

| Question | Where to Read |
|---|---|
| Current SOTA numbers and benchmark descriptions | [`evaluation/leaderboard.md`](evaluation/leaderboard.md) |

---

## Reading Notes

10 detailed paper reading notes covering foundational works:

| Paper | Topic | Note |
|---|---|---|
| InternVL3 | Foundation Model | [`reading_notes/2025-04_InternVL3.md`](reading_notes/2025-04_InternVL3.md) |
| InternVL3.5 | Foundation Model | [`reading_notes/2025-08_InternVL35.md`](reading_notes/2025-08_InternVL35.md) |
| Qwen2.5-VL | Foundation Model | [`reading_notes/2025-02_Qwen25-VL.md`](reading_notes/2025-02_Qwen25-VL.md) |
| Janus-Pro | Unified Generation | [`reading_notes/2025-01_Janus-Pro.md`](reading_notes/2025-01_Janus-Pro.md) |
| BLIP3-o | Unified Generation | [`reading_notes/2025-05_BLIP3-o.md`](reading_notes/2025-05_BLIP3-o.md) |
| PEARL | Training (RLVR) | [`reading_notes/2025-11_PEARL.md`](reading_notes/2025-11_PEARL.md) |
| R1-Zero Aha Moment | Reasoning | [`reading_notes/2025-03_R1-Zero-Aha-Moment.md`](reading_notes/2025-03_R1-Zero-Aha-Moment.md) |
| VLM-R1 | Reasoning | [`reading_notes/2025-03_VLM-R1.md`](reading_notes/2025-03_VLM-R1.md) |
| VLM4VLA | Application (Embodied) | [`reading_notes/2026-01_VLM4VLA.md`](reading_notes/2026-01_VLM4VLA.md) |
| Unified Models Survey | Survey | [`reading_notes/2025-05_Unified-Survey.md`](reading_notes/2025-05_Unified-Survey.md) |

---

## Data Sources (Awesome Lists)

See [`awesome_lists.md`](awesome_lists.md) for details. Primary sources:

| Repository | Stars | Focus |
|---|---|---|
| [BradyFU/Awesome-Multimodal-Large-Language-Models](https://github.com/BradyFU/Awesome-Multimodal-Large-Language-Models) | 17.3k | General MLLM, most comprehensive |
| [showlab/Awesome-Unified-Multimodal-Models](https://github.com/showlab/Awesome-Unified-Multimodal-Models) | 807 | Unified generation-understanding |
| [yaotingwangofficial/Awesome-MCoT](https://github.com/yaotingwangofficial/Awesome-MCoT) | 977 | Multimodal CoT / RLVR |
| [xlite-dev/Awesome-LLM-Inference](https://github.com/xlite-dev/Awesome-LLM-Inference) | — | Inference efficiency / KV cache |
| [jonyzhang2023/awesome-embodied-vla-va-vln](https://github.com/jonyzhang2023/awesome-embodied-vla-va-vln) | — | VLA / Embodied AI |
| [gokayfem/awesome-vlm-architectures](https://github.com/gokayfem/awesome-vlm-architectures) | — | VLM architecture taxonomy |

---

## Key Takeaways (Executive Summary)

1. **Pre-training paradigm shift**: VLMs are transitioning from "text LLM + vision adapter" to "native multimodal pre-training" (exemplified by InternVL3).

2. **Standard post-training pipeline**: `SFT → MPO/DPO → RLVR`. Cascade RL (InternVL3.5) represents the most complete industrial practice to date. DAPO and PRIME represent the next generation.

3. **Fundamental limitation of RLVR**: It only verifies the final textual answer while ignoring the correctness of upstream visual perception. PEARL is currently the most direct solution.

4. **Visual token efficiency**: ViR (dynamic routing compression) + DvD (ViT/LLM split across GPUs) form the efficiency foundation of InternVL3.5-Flash; Qwen2.5-VL's Window Attention reduces ViT complexity from O(n^2) to O(n).

5. **Core tension in unified models**: Understanding requires high-dimensional semantic encoding, while generation requires low-level discrete tokens. The Janus series resolves this via decoupled dual pathways; Emu3/BLIP3-o unify processing through pure AR / flow matching.

6. **Applications expanding rapidly**: Agentic VLMs (GUI agents achieving 92.61% on ScreenSpot-V2), document understanding (OCRBench 906), video understanding (hour-scale temporal reasoning), and embodied AI (sim-to-real transfer) are all active frontiers.

7. **Three structural ceilings**: Basic visual perception (BABYVISION shows 44.4% human-machine gap), reward model accuracy (GPT-4o achieves only 65.4%), and domain gap of visual encoders in embodied control.

---

*Last updated: 2026-04-12*
