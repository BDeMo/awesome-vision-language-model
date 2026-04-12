# InternVL Series In-Depth Analysis

> Covers InternVL3 (arXiv:2504.10479) and InternVL3.5 (arXiv:2508.18265).  
> The current absolute SOTA representative among open-source multimodal models.

---

## I. InternVL3

### Core Innovation: Native Multimodal Pre-Training

**Problem Diagnosis**:  
The fundamental contradiction of the traditional pipeline (text LLM -> vision adapter alignment) lies in the fact that bridging the modality gap requires OCR auxiliary data, delicate parameter freezing strategies, and multi-stage fine-tuning schedules to prevent language capability degradation (语言能力退化).

**InternVL3's Solution**:  
Simultaneously expose the model to multimodal data and pure-text corpora from the pre-training stage onward, jointly acquiring language and vision capabilities in a **single pre-training phase**.

**Derived Effect** (a counter-intuitive but important conclusion):  
The InternVL3 series' **pure language capability surpasses Qwen2.5 Chat at the same scale**, proving that joint pre-training does not come at the expense of language ability.

### Architecture Components

| Component | Design |
|---|---|
| Vision Encoder | InternViT-6B (448px-V2.5) |
| Language Backbone | Qwen2.5 series (various scales) |
| Position Encoding | **V2PE** (Variable Visual Position Encoding) |
| Projector | MLP |

**V2PE (Key Innovation)**:  
Uses smaller, more flexible position increments for visual tokens (rather than the uniform +1 used for text tokens), significantly expanding multimodal context processing capability without over-extending the position window.

### Post-Training Pipeline

```
Pre-Training -> SFT -> MPO (Mixed Preference Optimization) -> Test-Time Scaling
```

- **MPO**: Mixed Preference Optimization (混合偏好优化), combining DPO with contrastive loss, particularly effective for reasoning tasks
- **Test-Time Scaling**: Best-of-N sampling + VisualPRM-v1 as a critic to select the optimal output

### Performance

| Benchmark | InternVL3-78B | GPT-4o |
|---|---|---|
| MMMU | **72.2** | ~69 |
| RealWorldQA | **78.0** | 75.4 |
| WildVision | 73.6 | **80.6** |
| VSI-Bench (Spatial Reasoning) | **48.4** | < InternVL3 |

---

## II. InternVL3.5

### Core Innovation 1: Cascade RL

**Motivation**: Single-stage RLVR tends to be unstable and struggles to balance exploration and convergence.

**Design**: Two-stage progressive reinforcement:

```
Stage 1: MPO (Offline RL)
  +-- Uses preference pairs, stable convergence, coarse alignment

Stage 2: GSPO (Online RL)
  +-- Online sampling, fine-grained alignment, focuses on reasoning chain quality
```

**Result**: Overall reasoning performance +16.0% (vs InternVL3).

### Core Innovation 2: Visual Resolution Router (ViR)

**Problem**: Semantic complexity varies drastically across different image regions; a uniform compression rate is suboptimal.

**Design**: For each patch of every image, route to an appropriate compression rate based on semantic richness (high-density patches retain more tokens; low-density patches are aggressively compressed).

**Result**: Up to 50% reduction in visual tokens with nearly no performance loss.

### Core Innovation 3: Decoupled Vision-Language Deployment (DvD)

Places the ViT (vision encoder) and LLM on separate GPUs to maximize computational parallelism and hardware utilization. DvD can be seamlessly combined with ViR, achieving 4.05x inference speedup.

### Core Innovation 4: Visual Consistency Learning (ViCO)

**Purpose**: Integrate ViR into post-training so the model produces consistent responses across different compression rates.

**Design**:
```
Given a sample, each image patch is represented at two granularities: 256 tokens and 64 tokens.
Training objective: minimize KL divergence of the response distributions under the two representations.
A reference model (frozen) + current model jointly participate, similar to a DPO-style alignment framework.
```

**Product**: InternVL3.5-Flash (efficient inference variant).

### Test-Time Scaling Implementation Details

**Deep Thinking**: Activates Thinking mode, guiding the model to explicitly decompose steps and verify intermediate conclusions before generating the answer.

**Parallel Thinking**: Best-of-N + VisualPRM-v1.1 as a critic to select the optimal output from multiple reasoning candidates.

**Important Observation**:  
TTS is effective for reasoning tasks; for perception/understanding tasks (where the model is already strong enough), activating TTS yields no significant improvement -- suggesting that perception and reasoning capabilities follow different scaling laws (扩展规律).

### Performance Ranking (Composite Average Score)

```
GPT-5           76.5
Gemini-2.5 Pro  75.1
----------------------- Closed-source ceiling
InternVL3.5-241B 72.6
GLM-4.5V-106B   70.5
InternVL3.5-38B  70.4
InternVL3.5-14B  67.6
----------------------- Open-source main tier
Qwen2.5-VL-72B   58.8
GPT-4o           56.9
```

---

## III. Key Citations

```bibtex
@article{zhu2025internvl3,
  title={InternVL3: Exploring Advanced Training and Test-Time Recipes for Open-Source Multimodal Models},
  author={Zhu, Jinguo and Wang, Weiyun and Chen, Zhe and ...},
  journal={arXiv preprint arXiv:2504.10479},
  year={2025}
}

@article{wang2025internvl3_5,
  title={InternVL3.5: Advancing Open-Source Multimodal Models in Versatility, Reasoning, and Efficiency},
  author={Wang, Weiyun and Gao, Zhangwei and ...},
  journal={arXiv preprint arXiv:2508.18265},
  year={2025}
}

@article{wang2024mpo,
  title={Enhancing the Reasoning Ability of Multimodal Large Language Models via Mixed Preference Optimization},
  author={Wang, Weiyun and Chen, Zhe and ...},
  journal={arXiv preprint arXiv:2411.10442},
  year={2024}
}
```

---

## IV. Research Implications

1. **V2PE is generalizable (V2PE 思路可推广)**: Using heterogeneous position increments for visual tokens is more flexible than fixed RoPE, and is worth validating in other architectures.
2. **ViCO's potential (ViCO 的潜力)**: Incorporating visual token compression rates into post-training consistency alignment represents a new paradigm for efficiency-aware post-training.
3. **Cascade RL's generality (Cascade RL 的通用性)**: The two-stage design of offline warm-up + online fine-tuning offers better stability than direct online RLVR, and is worth further investigation.

---

*Sources: arXiv:2504.10479, arXiv:2508.18265, internvl.github.io*
