# Benchmarks & SOTA Leaderboard

> Updated as of 2026-04-11. Current best numbers across multimodal benchmarks.

---

## 1. Overall Ranking (Open-Source, InternVL3.5 Average Score)

Benchmark suite: MMBench-v1.1 / MMStar / BLINK / HallusionBench / AI2D / OCRBench / MMVet / MME-RealWorld / MVBench / VideoMME / MMMU / MathVista / MathVision / MathVerse / DynaMath / WeMath / LogicVista / MATH500 / AIME24 / AIME25 / GPQA / MMLU-Pro / GAOKAO / IFEval / SGP-Bench / VSI-Bench / ERQA / SpaCE-10 / OmniSpatial

| Model | Avg. Score | Type |
|---|---|---|
| GPT-5 | 76.5 | Proprietary |
| Gemini-2.5 Pro | 75.1 | Proprietary |
| **InternVL3.5-241B-A28B** | **72.6** | Open-source SOTA |
| GLM-4.5V-106B-A12B | 70.5 | Open-source |
| InternVL3.5-38B | 70.4 | Open-source |
| InternVL3.5-14B | 67.6 | Open-source |
| Step-3-321B-A38B | 65.9 | Proprietary |
| Claude 3.7 Sonnet | 65.3 | Proprietary |
| InternVL3.5-8B | 65.2 | Open-source |
| InternVL3.5-20B-A4B | 64.4 | Open-source |
| MiMo-VL-RL-7B | 63.6 | Open-source |
| GLM-4.1V-9B | 62.2 | Open-source |
| InternVL3.5-4B | 60.8 | Open-source |
| **Qwen2.5-VL-72B** | **58.8** | Open-source |
| Kimi-VL-2506-16B-A3B | 58.8 | Open-source |
| GPT-4o | 56.9 | Proprietary |
| Qwen2.5-VL-32B | 55.0 | Open-source |
| InternVL3.5-2B | 53.8 | Open-source |
| Gemma-3-27B | 50.9 | Open-source |
| Qwen2.5-VL-7B | 50.7 | Open-source |

---

## 2. Per-Dimension SOTA

### MMMU (Multi-Discipline University-Level Knowledge Reasoning)

| Model | Score |
|---|---|
| Gemini-2.5 Pro | ~75 |
| GPT-5 | ~76 |
| InternVL3.5-241B | 72.6+ |
| InternVL3-78B | 72.2 (open-source SOTA at time of release) |
| Qwen2.5-VL-72B | 70.2 |
| InternVL3.5-38B | 70.4 |

### Mathematical Reasoning (MathVista / MathVision)

| Model | MathVista | Notes |
|---|---|---|
| STEP3-VL-10B | - | AIME2025: 94.43% (TTS) |
| Qwen2.5-VL-72B | 74.8 | |
| Qwen2.5-VL-7B | ~68 | Strong baseline for small models |

### Spatial Reasoning (VSI-Bench)

| Model | Score |
|---|---|
| InternVL3-8B | 42.1 (open-source leader) |
| InternVL3-38B | 48.9 |
| InternVL3-78B | 48.4 |
| GPT-4o | < InternVL3 |
| Gemini-1.5 Flash/Pro | < InternVL3 |

### GUI Interaction (ScreenSpot-V2)

| Model | Score |
|---|---|
| STEP3-VL | 92.61% |

### Visual Reward Model (VL-RewardBench)

| Model | Accuracy |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| LLaMA-3.2-90B | 53.9% |
| Qwen2-VL-72B | 43.0% |

### Basic Visual Perception (BABYVISION)

| Model | Accuracy |
|---|---|
| Adult humans | 94.1% |
| Gemini3-Pro-Preview | 49.7% (best model) |
| 3-year-old children | ~50% |
| Most frontier MLLMs | Below 3-year-old level |

---

## 3. Key Benchmark Descriptions

### Understanding & Reasoning

| Benchmark | Focus | Difficulty |
|---|---|---|
| MMMU | University-level multi-discipline knowledge + reasoning | High |
| MathVista | Visual mathematical reasoning | High |
| MathVision | Complex mathematical scene diagrams | Very High |
| MathVerse | Mathematical scene variants | High |
| BLINK | Basic visual perception (perception beyond language) | Medium |
| AI2D | Science diagram understanding | Medium |
| GPQA | Expert-level scientific QA | Very High |

### Hallucination & Reliability

| Benchmark | Focus |
|---|---|
| HallusionBench | Comprehensive visual hallucination evaluation |
| POPE | Object hallucination (existence) |
| MME-RealWorld | Real-world high-resolution scenarios |

### Video Understanding

| Benchmark | Focus |
|---|---|
| VideoMME | Comprehensive short & long video |
| MVBench | Multi-dimensional video understanding |
| LongVideoBench | Long video QA |

### Agentic / GUI

| Benchmark | Focus |
|---|---|
| ScreenSpot-V2 | GUI element grounding |
| SGP-Bench | Multi-step GUI task planning |

### Spatial Reasoning

| Benchmark | Focus |
|---|---|
| VSI-Bench | 3D spatial intelligence |
| ERQA | Environment reasoning |
| SpaCE-10 | Spatial relation understanding |
| OmniSpatial | Comprehensive spatial cognition |
| MINDCUBE | Cross-view spatial mental models (near random chance) |

---

## 4. Document / OCR Benchmarks

| Benchmark | Focus | Top Model | Score |
|---|---|---|---|
| OCRBench | General OCR capability | InternVL3-78B | 906 |
| OCRBench v2 | Extended OCR evaluation | Gemini 2.5 Pro | — |
| DocVQA | Document visual QA | Qwen2.5-VL-72B | 96.4 |
| ChartQA | Chart comprehension | InternVL3.5-241B | — |
| TextVQA | Text in natural images | InternVL3-78B | — |
| AI2D | Science diagrams | GPT-4o | 94.2 |
| InfoVQA | Infographic understanding | Qwen2.5-VL-72B | — |

Cross-reference: [`applications/document_ocr.md`](../applications/document_ocr.md) for detailed analysis.

---

## 5. Video Understanding Benchmarks

| Benchmark | Focus | Top Model | Score |
|---|---|---|---|
| Video-MME | Comprehensive video QA | Gemini 2.5 Pro | 84.8 |
| MVBench | Multi-dimensional video | InternVL3.5-241B | — |
| LongVideoBench | Hour-scale video QA | Gemini 2.5 Pro | — |
| EgoSchema | Egocentric video understanding | — | — |
| MLVU | Multi-task long video | — | — |

Cross-reference: [`applications/video_understanding.md`](../applications/video_understanding.md) for detailed analysis.

---

## 6. Agentic / GUI Benchmarks (Expanded)

| Benchmark | Focus | Top Model | Score |
|---|---|---|---|
| ScreenSpot-V2 | GUI element grounding | STEP3-VL | 92.61% |
| ScreenSpot-Pro | Professional GUI grounding | — | — |
| SGP-Bench | Multi-step GUI planning | — | — |
| WebArena | Web browser interaction | Agent S | ~55-60% |
| OSWorld | OS-level computer use | Agent S | 72.6% |
| AndroidControl | Mobile GUI control | — | — |
| MobileBench | Mobile agent evaluation | — | — |

Cross-reference: [`applications/agentic_vlm.md`](../applications/agentic_vlm.md) for detailed analysis.

---

## 7. Important Notes

1. **Benchmark contamination**: Proprietary models such as GPT-5 and Gemini 2.5 Pro may suffer from training set contamination on certain benchmarks. Experiments on JEE Advanced 2025 show that proprietary models exhibit larger score drops after data leakage.
2. **Evaluation tools**: OpenCompass and VLMEvalKit are the mainstream evaluation frameworks. Scores for the same model may vary across different tools.
3. **Spatial reasoning is a shared weakness**: Regardless of whether a model is open-source or proprietary, all models significantly underperform humans on spatial reasoning tasks such as VSI-Bench and MINDCUBE. This remains a common research gap.

---

*Sources: arXiv:2508.18265 (InternVL3.5), arXiv:2504.10479 (InternVL3), VL-RewardBench, BABYVISION benchmark*
