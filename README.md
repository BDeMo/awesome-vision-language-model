# Awesome VLM Research — Personal Knowledge Base

> A systematic compilation based on top-venue papers (2025-2026), technical reports, and GitHub Awesome lists.  
> Continuously updated, covering **Model Landscape / Training Paradigms / Reasoning Enhancement / Visual Encoding Efficiency / Unified Generation-Understanding / Embodied AI**.

---

## Directory Structure

```
awesome-vision-language-model/
├── README.md                   ← This file: navigation overview
├── models/
│   ├── internvl.md             ← InternVL3 / InternVL3.5 deep dive
│   ├── qwen_vl.md              ← Qwen2.5-VL / Qwen3-VL deep dive
│   └── unified_models.md       ← Unified understanding-generation models (Janus, Show-o, Emu3...)
├── topics/
│   ├── post_training.md        ← Post-training techniques (SFT → MPO → RLVR)
│   ├── reasoning.md            ← Multimodal reasoning (MCoT, RLVR, TTS)
│   ├── visual_encoding.md      ← Visual encoding & token compression
│   ├── hallucination.md        ← Hallucination & reward models
│   └── embodied.md             ← Embodied VLM / VLA
├── benchmarks/
│   └── leaderboard.md          ← Key benchmarks & current SOTA numbers
├── reading_notes/
│   └── template.md             ← Paper reading notes template
├── scripts/
│   └── fetch_paper.sh          ← Quick arXiv abstract fetcher
└── awesome_lists.md            ← Index of all Awesome lists
```

---

## Quick Navigation

### Looking for...

| Question | Where to Read |
|---|---|
| Who is the current open-source SOTA and by how much? | [`benchmarks/leaderboard.md`](benchmarks/leaderboard.md) |
| Architectural differences between InternVL3 and Qwen2.5-VL | [`models/internvl.md`](models/internvl.md) + [`models/qwen_vl.md`](models/qwen_vl.md) |
| How RLVR is applied to VLMs and its pitfalls | [`topics/post_training.md`](topics/post_training.md) |
| Taxonomy of multimodal reasoning / MCoT methods | [`topics/reasoning.md`](topics/reasoning.md) |
| How to compress visual tokens and the trade-offs | [`topics/visual_encoding.md`](topics/visual_encoding.md) |
| Which unified generation-understanding architecture is best | [`models/unified_models.md`](models/unified_models.md) |
| VLM for robotics / Embodied AI | [`topics/embodied.md`](topics/embodied.md) |
| Root causes and mitigation of hallucination | [`topics/hallucination.md`](topics/hallucination.md) |

---

## Data Sources (Awesome Lists)

See [`awesome_lists.md`](awesome_lists.md) for details. Primary sources:

| Repository | Stars | Focus |
|---|---|---|
| [BradyFU/Awesome-Multimodal-Large-Language-Models](https://github.com/BradyFU/Awesome-Multimodal-Large-Language-Models) | 17.3k | General MLLM, most comprehensive |
| [showlab/Awesome-Unified-Multimodal-Models](https://github.com/showlab/Awesome-Unified-Multimodal-Models) | 807 | Unified generation-understanding |
| [AIDC-AI/Awesome-Unified-Multimodal-Models](https://github.com/AIDC-AI/Awesome-Unified-Multimodal-Models) | - | Maintained by Alibaba, includes survey |
| [yaotingwangofficial/Awesome-MCoT](https://github.com/yaotingwangofficial/Awesome-MCoT) | 977 | Multimodal CoT / RLVR |
| [xlite-dev/Awesome-LLM-Inference](https://github.com/xlite-dev/Awesome-LLM-Inference) | - | Inference efficiency / KV cache |
| [jonyzhang2023/awesome-embodied-vla-va-vln](https://github.com/jonyzhang2023/awesome-embodied-vla-va-vln) | - | VLA / Embodied AI |
| [gokayfem/awesome-vlm-architectures](https://github.com/gokayfem/awesome-vlm-architectures) | - | VLM architecture taxonomy |

---

## Key Takeaways (Executive Summary)

1. **Pre-training paradigm shift**: VLMs are transitioning from "text LLM + vision adapter" to "native multimodal pre-training" (exemplified by InternVL3).

2. **Standard post-training pipeline**: `SFT → MPO/DPO → RLVR`. Cascade RL (InternVL3.5) represents the most complete industrial practice to date.

3. **Fundamental limitation of RLVR**: It only verifies the final textual answer while ignoring the correctness of upstream visual perception. PEARL is currently the most direct solution.

4. **Visual token efficiency**: ViR (dynamic routing compression) + DvD (ViT/LLM split across GPUs) form the efficiency foundation of InternVL3.5-Flash; Qwen2.5-VL's Window Attention reduces ViT complexity from O(n^2) to O(n).

5. **Core tension in unified models**: Understanding requires high-dimensional semantic encoding, while generation requires low-level discrete tokens. The Janus series resolves this via decoupled dual pathways; Emu3/BLIP3-o unify processing through pure AR.

6. **Three structural ceilings**: Basic visual perception (BABYVISION shows 44.4% human-machine gap), reward model accuracy (GPT-4o achieves only 65.4%), and domain gap of visual encoders in embodied control.

---

*Last updated: 2026-04-11*
