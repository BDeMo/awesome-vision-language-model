# GPT-4o / GPT-5 Vision Capabilities

> Covers GPT-4o (May 2024) and GPT-5 (August 2025).  
> The de facto evaluation ceiling for VLM research — most papers benchmark against these models.

---

## I. GPT-4o

### Native Omni-Modal Architecture

**Key Design Principle**: GPT-4o is the first model from OpenAI trained end-to-end as a single neural network across text, audio, and image modalities — not a separate vision encoder bolted onto an LLM.

**What is Known**:
- Unified tokenization across modalities (details unpublished)
- End-to-end multimodal pre-training, not adapter-based
- Supports image input at multiple resolutions (auto-tiling)
- Real-time audio and image processing in a single forward pass

### Performance

| Benchmark | GPT-4o | Notes |
|---|---|---|
| MMMU | 68.3 | Mid-tier by 2025 standards |
| MathVista | 67.7 | Solid math reasoning |
| DocVQA | 92.8 | Strong document understanding |
| AI2D | 94.2 | Science diagram comprehension |
| Composite Avg | 56.9 | Per InternVL3.5 evaluation methodology |

**Historical Significance**: GPT-4o was the capability frontier in mid-2024; by late 2025, open-source models (InternVL3.5, GLM-4.5V) had surpassed it on most benchmarks.

---

## II. GPT-5

### Overview

**Release**: August 2025. Current overall SOTA across multimodal benchmarks.

**Architecture** (limited public details):
- Unified routing system: lightweight model + deep reasoning model + learned router
- Extended context window with native multimodal support
- 45% fewer factual errors compared to GPT-4o (per OpenAI)
- Supports structured visual reasoning with chain-of-thought

### Performance

| Benchmark | GPT-5 | GPT-4o | Delta |
|---|---|---|---|
| MMMU | 84.2 (w/ thinking) | 68.3 | +15.9 |
| AIME 2025 | 94.6 | — | — |
| SWE-bench | 74.9 | — | — |
| Composite Avg | **76.5** | 56.9 | +19.6 |

**GPT-5.2** (latest iteration, early 2026): MMMU-Pro 86.5%, Video-MMMU 90.5%.

---

## III. Role as Evaluation Ceiling

GPT-4o and GPT-5 serve a unique role in VLM research:

1. **Universal reference point**: Nearly every open-source VLM paper includes GPT-4o/5 in its comparison table
2. **Capability target**: Open-source models measure progress by closing the gap to GPT-5
3. **Reward model backbone**: GPT-4o is frequently used as a judge in VLM evaluation (e.g., LLM-as-a-Judge, WildVision scoring)
4. **Data generation source**: GPT-4o/5 outputs are widely used for synthetic SFT data generation (ShareGPT4V, ALLaVA)

**Current Gap** (Composite Average):
```
GPT-5             76.5
Gemini-2.5 Pro    75.1   (-1.4)
------------------------- Closed-source
InternVL3.5-241B  72.6   (-3.9)
GLM-4.5V-106B     70.5   (-6.0)
------------------------- Open-source
```

---

## IV. Known Limitations

| Limitation | Details |
|---|---|
| Closed-source | No published architecture, training data, or methodology |
| No vision fine-tuning | API-only access; cannot fine-tune visual capabilities |
| Benchmark contamination risk | Training data unknown; potential overlap with evaluation sets |
| Spatial reasoning weakness | InternVL3-78B outperforms GPT-4o on VSI-Bench (spatial) |
| Cost | API pricing limits large-scale research evaluation |
| Reproducibility | Non-deterministic outputs; model versions change without notice |

---

## V. Cross-Model Comparison

| Dimension | GPT-5 | Gemini 2.5 Pro | InternVL3.5-241B | Qwen2.5-VL-72B |
|---|---|---|---|---|
| Composite Avg | **76.5** | 75.1 | 72.6 | 58.8 |
| Open Source | No | No | Yes | Yes |
| Architecture Published | No | No | Yes | Yes |
| Fine-tunable | No | Limited | Yes | Yes |
| Context Length | ~128K | 1M+ | ~256K | ~128K |
| Video Support | Yes | Yes (native) | Yes | Yes (native) |
| Agentic Use | Tool use API | Tool use API | — | GUI grounding |

---

## VI. Key Citations

```bibtex
@misc{openai2024gpt4o,
  title={Hello GPT-4o},
  author={OpenAI},
  year={2024},
  howpublished={\url{https://openai.com/index/hello-gpt-4o/}}
}

@misc{openai2025gpt5,
  title={Introducing GPT-5},
  author={OpenAI},
  year={2025},
  howpublished={\url{https://openai.com/index/introducing-gpt-5/}}
}
```

---

## VII. Research Implications

1. **The closing gap (差距正在缩小)**: Open-source models have progressed from ~20-point deficits (GPT-4V era) to <4 points behind GPT-5, suggesting that architectural innovations and training recipes are converging.
2. **Evaluation methodology concerns (评估方法论隐忧)**: Heavy reliance on GPT-4o as a judge introduces circular bias — the field needs independent evaluation frameworks.
3. **Diminishing ceiling value (天花板参考价值递减)**: As open-source models approach parity, the research community needs new capability frontiers beyond benchmark scores.

---

*Sources: openai.com, InternVL3.5 leaderboard evaluation, community benchmarks*
