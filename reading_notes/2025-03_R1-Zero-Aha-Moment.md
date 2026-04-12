# R1-Zero's "Aha Moment" in Visual Reasoning

---

## Basic Information

| Field | Content |
|---|---|
| **Title** | R1-Zero's "Aha Moment" in Visual Reasoning on a 2B Non-SFT Model |
| **arXiv** | arXiv:2503.05132 |
| **Venue** | arXiv preprint (March 2025) |
| **Authors / Affiliations** | Hengguang Zhou, Xiruo Li, Ruochen Wang, Minhao Cheng (Penn State University) |
| **Date** | 2025-03-07 |
| **Tags** | `#RLVR` `#emergent-reasoning` `#small-models` |
| **Relevance to my work** | High |

---

## One-Sentence Summary

> This paper demonstrates that applying GRPO-based RLVR directly to a 2B-parameter VLM without any SFT warm-up can produce emergent self-verification and reasoning behaviors ("aha moment") on visual reasoning tasks, challenging the assumption that SFT is a prerequisite for RL-based reasoning.

---

## Motivation (Problem)

**What deficiency of existing methods is this paper's entry point?**

DeepSeek-R1 showed that reinforcement learning with verifiable rewards (RLVR) can elicit emergent reasoning in large language models. However, it remained unclear whether:

1. RLVR can produce similar emergent reasoning in the **visual** domain, not just text.
2. The "aha moment" phenomenon can occur at **small model scales** (2B parameters).
3. SFT warm-up is truly necessary, or whether RLVR alone on a **non-SFT base model** suffices.

This paper directly addresses all three questions by applying RLVR to a 2B non-SFT VLM and observing emergent reasoning behaviors.

---

## Method

**What is the core design?**

- **Base model**: Qwen2-VL-2B-Instruct (used as a non-SFT starting point for RL; the instruct version provides basic instruction-following without task-specific SFT).
- **RL algorithm**: Group Relative Policy Optimization (GRPO), which eliminates the need for a separate critic/value model by computing advantages relative to a group of sampled outputs.
- **Training data**: Visual reasoning tasks with verifiable answers (geometry, counting, spatial reasoning). Rule-based reward: correct answer = +1, incorrect = 0, with a format reward encouraging structured thinking.
- **Reward design**: Binary outcome reward combined with a format reward that encourages the model to produce `<think>...</think>` reasoning traces before `<answer>...</answer>`.

```
GRPO Process:
  For each question q:
    Sample G outputs {o_1, ..., o_G} from current policy
    Compute rewards r_i for each output (rule-based correctness check)
    Compute group-relative advantages: A_i = (r_i - mean(r)) / std(r)
    Update policy using clipped surrogate objective with KL penalty
```

Key design choices:
- No SFT stage at all -- RL is applied directly to the base VLM.
- Temperature and sampling parameters tuned to encourage exploration in early training.
- Training dataset is deliberately kept small and focused on verifiable tasks.

---

## Experiments

**Most important experimental results:**

| Benchmark | R1-Zero (2B) | Qwen2-VL-2B Base | SFT-then-RL (2B) | Delta (vs Base) |
|---|---|---|---|---|
| MathVista | ~36 | ~30 | ~38 | +6 |
| GeoQA | ~58 | ~47 | ~56 | +11 |
| CLEVR-Math | ~62 | ~50 | ~60 | +12 |

**Key ablations:**

- **SFT warm-up vs. no SFT**: Surprisingly, RLVR without SFT achieves competitive or even slightly better performance on some benchmarks compared to SFT-then-RL, suggesting SFT warm-up can constrain exploration.
- **Format reward importance**: Removing the format reward significantly degrades reasoning quality -- the model stops producing structured thinking traces.
- **Training data scale**: Even with a small dataset (~5K-10K samples), emergent reasoning behaviors appear, indicating data efficiency of the RLVR approach.
- **Model scale**: 2B is sufficient for observing the "aha moment", but the effect strengthens with scale.

---

## Strengths

1. **Strong empirical evidence against the SFT-first orthodoxy**: Demonstrates that RLVR alone can elicit structured visual reasoning on a non-SFT model, which is a surprising and practically important finding that reduces the data annotation burden.
2. **Thorough ablation studies**: Systematic investigation of SFT warm-up, format rewards, data scale, and training dynamics provides actionable insights for practitioners working on small-model reasoning.
3. **Emergent behavior documentation**: Careful qualitative analysis of the "aha moment" -- where the model spontaneously develops self-verification and backtracking behaviors during training -- adds valuable understanding of how reasoning emerges from RL.

---

## Weaknesses / Questions

1. **Limited task diversity**: Experiments focus primarily on geometry and math-related visual reasoning with clear verifiable answers. It is unclear whether the approach generalizes to open-ended visual reasoning (VQA, visual description) where reward design is harder.
2. **Base model choice may confound claims**: Using Qwen2-VL-2B-Instruct (which has some instruction tuning) as the "non-SFT" model is debatable -- the instruct training may provide sufficient structure for RL to work. A truly raw base model experiment would strengthen the claims.
3. **Scalability and compute analysis**: The paper does not provide detailed comparison of training compute (wall-clock time, GPU hours) between the SFT-then-RL and pure RLVR pipelines. If RLVR requires significantly more RL steps to compensate for the missing SFT, the practical advantage is reduced.

---

## Relation to Prior Work

**Key works cited by this paper:**

- **DeepSeek-R1** (2025): The foundational work showing emergent reasoning via RLVR in LLMs, including the original "aha moment" observation in the text domain. R1-Zero extends this to the visual domain and smaller scales.
- **GRPO** (Shao et al., 2024): The RL algorithm used, which avoids training a separate value network by using group-relative advantages.
- **Qwen2-VL** (2024): The base VLM architecture used for experiments.

**Subsequent / concurrent works:**

- **VLM-R1** (arXiv:2504.07615): Applies R1-style training to 7B VLMs with SFT warm-up, achieving more stable and generalizable results but at larger scale.
- **LMM-R1** (arXiv:2503.07536): Two-stage rule-based RL for 3B models, complementary approach.
- **PEARL** (arXiv:2511.18437): Addresses the perception-reasoning gap that R1-Zero does not explicitly handle.

---

## Implications for My Research

- The finding that SFT warm-up is not strictly necessary opens the possibility of applying RLVR directly to base VLMs in our pipeline, potentially saving significant annotation cost for the SFT stage.
- The format reward design (encouraging `<think>` / `<answer>` structure) is a lightweight but effective technique that could be incorporated into any RLVR setup.
- The observation that small models (2B) can exhibit emergent reasoning suggests that compute-efficient reasoning distillation from small RLVR-trained models may be viable.
- The limitations around perception-heavy tasks (vs. reasoning-heavy tasks) align with PEARL's findings and suggest that perception gating or visual tool augmentation may be necessary complements to pure RLVR.

---

## Code / Data

- **Code**: https://github.com/turningpoint-ai/rl-visual-reasoning
- **Model weights**: Available on HuggingFace (turningpoint-ai)
- **Dataset**: Curated from publicly available visual math/geometry benchmarks with verifiable answers

---

*Date read: 2026-04-11*
