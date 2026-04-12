# Other Notable VLMs (2024--2026)

> Brief profiles of significant VLMs that do not warrant individual deep-dive files but are important reference points in the landscape.

---

## I. Cambrian-1

**Origin**: NYU VISIONx Lab (arXiv:2406.16860, June 2024)

**Core Contribution**: A systematic study of visual representations for VLMs — tested 20+ vision encoders and their combinations.

**Key Innovation — Spatial Vision Aggregator (SVA)**:
- A learnable connector that dynamically selects and fuses features from multiple vision encoders
- Enables multi-encoder VLMs without linear token growth

| Scale | Backbone | MMMU |
|---|---|---|
| Cambrian-8B | LLaMA-3-8B | 42.7 |
| Cambrian-13B | Vicuna-13B | 44.3 |
| Cambrian-34B | Hermes-Yi-34B | 49.7 |

**Significance**: Demonstrated that vision encoder choice matters more than LLM scale for perception tasks. Released CV-Bench for spatial and 3D understanding evaluation.

---

## II. Molmo & PixMo

**Origin**: Allen AI (arXiv:2409.17146, September 2024)

**Core Contribution**: Fully open VLM with a uniquely constructed training dataset (PixMo) based on human speech-based dense captions and pointing data.

**Key Innovations**:
- **PixMo dataset**: Collected via speech-based image description (more natural and detailed than text annotation)
- **Pointing capability**: Native pixel-level pointing trained on human gaze/click data
- Scales: MolmoE-1B (MoE), Molmo-7B, Molmo-72B

**Significance**: Demonstrated that data quality and collection methodology can substitute for scale — Molmo-7B competes with much larger models. Fully open weights + data + code.

---

## III. MiniCPM-o 4.5

**Origin**: OpenBMB / Tsinghua (February 2026)

**Core Contribution**: Edge-deployable omni-modal model (~9B params) with real-time streaming capabilities.

**Architecture**: SigLIP-2 (vision) + Whisper-medium (audio) + Qwen3-8B (language)

**Key Features**:
- Full-duplex multimodal streaming (simultaneous input/output across modalities)
- OpenCompass composite score: 77.6
- Designed for on-device deployment (mobile, embedded systems)

**Significance**: Pushes the frontier of small VLMs — competitive with much larger models while targeting practical deployment scenarios.

---

## IV. GLM-4.5V / GLM-4.1V

**Origin**: Zhipu AI (智谱AI)

**GLM-4.5V** (2025):
- 106B total params / 12B active (MoE architecture)
- Composite average: 70.5 (top-tier open-source)
- Claimed 42 benchmark SOTAs at release

**GLM-4.1V-9B-Thinking** (2026):
- 9B dense model with reinforcement learning for reasoning
- Composite average: 62.2
- Hybrid thinking mode similar to Qwen3-VL

**Significance**: MoE approach for VLMs with aggressive sparsity (12B/106B active ratio), demonstrating efficiency-capability trade-offs at scale.

---

## V. STEP3-VL-10B

**Origin**: StepFun (阶跃星辰)

**Architecture**: 1.8B PE-lang visual encoder + 8B Qwen3 backbone, fully unfrozen pre-training on 1.2T tokens

**Standout Results**:

| Benchmark | Score | Rank |
|---|---|---|
| ScreenSpot-V2 | **92.61%** | #1 among all VLMs |
| AIME 2025 | **94.43%** | Surpasses most proprietary models |
| Composite Avg | 67.0 | Top-tier for 10B scale |

**Key Innovation**: PaCoRe (Parallel Cooperative Reasoning) — a test-time scaling strategy using cooperative verification across parallel reasoning paths.

**Significance**: Demonstrates that a 10B model can match or exceed much larger models through aggressive pre-training and sophisticated test-time scaling.

---

## VI. MiMo-VL-RL-7B

**Origin**: Xiaomi AI Lab

**Architecture**: Native-resolution ViT + MiMo-7B LLM, pre-trained on 2.4T tokens

**Key Innovation — MORL (Multi-Objective Reinforcement Learning)**:
- RL training targeting multiple objectives simultaneously (accuracy, reasoning quality, perception)
- OlympiadBench: 59.4 (exceptional for 7B scale)

**Significance**: Strongest RL-trained small VLM — validates that RLVR can be effective at 7B scale with proper training recipes.

---

## VII. Kimi-VL

**Origin**: Moonshot AI (月之暗面)

**Architecture**: MoonViT (native-resolution visual encoder) + MoE decoder (16B total / 2.8B active)

**Key Features**:
- 128K context window
- Native-resolution encoding (no forced resize)
- Composite average: 58.8

**Significance**: MoE-based VLM from a leading Chinese AI startup, demonstrating the trend toward sparse architectures for efficiency.

---

## VIII. PaliGemma 2

**Origin**: Google (October 2024)

**Architecture**: SigLIP-So400m (vision) + Gemma 2 (language)

| Scale | Parameters | Positioning |
|---|---|---|
| PaliGemma 2 3B | 3B | Lightweight research baseline |
| PaliGemma 2 10B | 10B | Mid-range, strong transfer |
| PaliGemma 2 28B | 28B | Full capability |

**Significance**: Research-friendly (Apache 2.0), strong OCR and transfer learning performance. Widely used as a baseline in academic papers due to clean codebase and good documentation.

---

## IX. IDEFICS 3

**Origin**: HuggingFace (August 2024)

**Architecture**: SigLIP + Llama 3.1 8B (no perceiver/Q-Former — direct projection)

**Key Design Choice**: Removed the Perceiver resampler used in IDEFICS 1/2, finding that simple MLP projection performs comparably with lower complexity.

**Significance**: Fully open (model, data, training code). Community-driven development. Important as a reproducible research baseline.

---

## X. Gemma-3-27B

**Origin**: Google (March 2025)

**Architecture**: SigLIP (vision) + Gemma 3 27B (language)

| Benchmark | Score |
|---|---|
| MMMU | 64.9 |
| Chatbot Arena Elo | 1339 |
| Composite Avg | 50.9 |

**Significance**: Strong open-weight model from Google. Bridges the gap between smaller research models (PaliGemma) and frontier proprietary models (Gemini).

---

## Summary Comparison

| Model | Org | Params | Open | Key Innovation | Best Benchmark |
|---|---|---|---|---|---|
| Cambrian-34B | NYU | 34B | Yes | Multi-encoder SVA | CV-Bench spatial |
| Molmo-72B | Allen AI | 72B | Yes | PixMo speech data | Pointing accuracy |
| MiniCPM-o 4.5 | OpenBMB | 9B | Yes | Edge streaming | OpenCompass 77.6 |
| GLM-4.5V | Zhipu | 106B/12B active | Yes | MoE VLM | Composite 70.5 |
| STEP3-VL-10B | StepFun | 10B | Yes | PaCoRe TTS | ScreenSpot 92.61% |
| MiMo-VL-RL-7B | Xiaomi | 7B | Yes | MORL training | OlympiadBench 59.4 |
| Kimi-VL | Moonshot | 16B/2.8B active | Yes | 128K MoE | Composite 58.8 |
| PaliGemma 2 | Google | 3-28B | Yes | Research baseline | OCR / transfer |
| IDEFICS 3 | HuggingFace | 8B | Yes | No perceiver | Reproducibility |
| Gemma-3-27B | Google | 27B | Yes | Open Google VLM | MMMU 64.9 |

---

*Sources: respective arXiv papers, model cards, official blogs, InternVL3.5 leaderboard evaluation*
