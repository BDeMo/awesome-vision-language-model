# InternVL3: Exploring Advanced Training and Test-Time Recipes for Open-Source Multimodal Models

## Basic Information

| Field | Content |
|---|---|
| **Title** | InternVL3: Exploring Advanced Training and Test-Time Recipes for Open-Source Multimodal Models |
| **arXiv** | arXiv:2504.10479 |
| **Venue** | arXiv 2025 |
| **Authors / Affiliations** | Jinguo Zhu, Weiyun Wang, Zhe Chen et al. / Shanghai AI Laboratory, Tsinghua University, Nanjing University, CUHK, USTC |
| **Date** | 2025-04 |
| **Tags** | `#VLM` `#native-pretraining` `#MPO` `#RLVR` `#test-time-scaling` |
| **Relevance to my work** | High |

---

## One-Sentence Summary

InternVL3 advances open-source multimodal models by introducing a native multimodal pre-training paradigm, mixed preference optimization (MPO), and test-time scaling strategies, achieving performance competitive with leading proprietary models across diverse vision-language benchmarks.

---

## Motivation (Problem)

Most existing open-source VLMs follow a post-hoc alignment approach: a pre-trained LLM is connected to a vision encoder via a projection layer, then fine-tuned on multimodal data. This pipeline treats vision as an add-on rather than a first-class modality, limiting deep cross-modal understanding. Additionally, preference optimization and test-time compute scaling remain underexplored in the multimodal domain compared to text-only LLMs. InternVL3 aims to close the gap between open-source and proprietary multimodal models by systematically improving training recipes (pre-training, SFT, preference optimization) and inference strategies (test-time scaling).

---

## Method

**Architecture:** InternVL3 retains the InternVL 2.5 architecture -- InternViT-6B vision encoder + dynamic resolution with pixel shuffle downsampling + an InternLM or Qwen-based LLM backbone. Model sizes range from 1B to 78B parameters.

**Key innovations:**

1. **Native Multimodal Pre-Training:** Instead of separately pre-training vision and language components, InternVL3 performs joint pre-training on interleaved image-text data alongside pure text data from the start. This allows the model to develop unified multimodal representations rather than retrofitting visual understanding onto a text-only model.

2. **Mixed Preference Optimization (MPO):** A unified preference learning framework that combines three loss components:
   - Supervised fine-tuning loss on the chosen response
   - Preference ranking loss (DPO-style) between chosen and rejected responses
   - Auxiliary KL regularization term
   Preference data is constructed using automated pipelines that generate chosen/rejected pairs for both text and multimodal tasks. MPO is applied after SFT.

3. **Test-Time Scaling:** InternVL3 explores Best-of-N sampling, majority voting, and budget forcing (controlling the generation length to encourage deeper reasoning) to improve performance on math and reasoning benchmarks at inference time without additional training.

4. **Training Pipeline:** Pre-training (native multimodal) -> Supervised Fine-Tuning (multi-task, high-quality data) -> MPO preference optimization -> optional RLVR for math reasoning.

---

## Experiments

**Most important experimental results (InternVL3-78B):**

| Benchmark | InternVL3-78B | GPT-4o | Qwen2.5-VL-72B |
|---|---|---|---|
| MMMU (val) | 72.2 | 70.3 | 70.2 |
| MathVista (mini) | 74.9 | 63.8 | 74.8 |
| OCRBench | 898 | 736 | 877 |
| MMBench-EN (v1.1) | 88.6 | 84.0 | 88.3 |
| MMStar | 72.5 | 64.7 | 68.3 |
| MEGA-Bench | 75.1 | 74.8 | -- |

**Key ablations:**

- Native multimodal pre-training provides consistent improvement over the post-hoc approach across all benchmarks, especially on tasks requiring deep vision-language integration.
- MPO improves over SFT-only models on reasoning tasks by 2-4 points, with the combined loss outperforming pure DPO or pure SFT baselines.
- Test-time scaling (Best-of-N with majority voting) provides up to 5+ point gains on math benchmarks for larger reasoning budgets.

---

## Strengths

1. **Systematic and comprehensive recipe:** The paper addresses the full pipeline from pre-training through inference, providing a holistic recipe rather than a single trick, making it highly reproducible for the community.
2. **Native multimodal pre-training is well-motivated and effective:** Moving away from the post-hoc alignment paradigm toward joint pre-training is a principled design choice, and the ablation clearly demonstrates its value.
3. **Strong open-source release:** The full model family (1B to 78B), training code, and data pipelines are released, making this one of the most complete open-source VLM efforts available.

---

## Weaknesses / Questions

1. **Compute cost of native pre-training is unclear:** The paper does not provide detailed cost comparisons between native multimodal pre-training and the traditional post-hoc approach, making it hard to assess the efficiency-performance tradeoff.
2. **MPO preference data construction details are limited:** The automated pipeline for generating chosen/rejected pairs could introduce systematic biases; more analysis of data quality and failure modes would strengthen the contribution.
3. **Test-time scaling gains are benchmark-dependent:** The improvements from test-time scaling are substantial on math/reasoning benchmarks but less clear for perception-heavy or open-ended generation tasks, leaving questions about general applicability.

---

## Relation to Prior Work

**Key works cited by this paper:**

- **InternVL 2.5** (Chen et al., 2024): Direct predecessor; InternVL3 builds on the same architecture but replaces the training paradigm.
- **Qwen2.5-VL** (Bai et al., 2025): Main open-source competitor with similar scale and benchmark coverage.
- **DPO / RLHF literature** (Rafailov et al., 2023): MPO extends DPO with a mixed objective combining SFT and preference ranking.
- **DeepSeek-R1 / QwQ**: Inspiration for test-time scaling and reasoning chain approaches adapted to the multimodal setting.

**Subsequent works that cite this paper:**

- Rapidly adopted as a baseline in multimodal reasoning and agent benchmarks due to strong open-source availability.

---

## Implications for My Research

- The native multimodal pre-training paradigm suggests that joint vision-language training from scratch may be more effective than adapting text-only models, which has implications for efficient training strategies.
- MPO provides a practical recipe for preference optimization in VLMs that could be adapted for domain-specific fine-tuning or applied to improve faithfulness in visual grounding tasks.
- Test-time scaling strategies (especially budget forcing) are directly applicable to improving reasoning performance without retraining, useful for deployment scenarios with flexible compute budgets.

---

## Code / Data

- **Code**: [https://github.com/OpenGVLab/InternVL](https://github.com/OpenGVLab/InternVL)
- **Model weights**: [https://huggingface.co/OpenGVLab/InternVL3-78B](https://huggingface.co/OpenGVLab/InternVL3-78B) (full family: 1B, 2B, 8B, 14B, 38B, 78B)
- **Dataset**: Training data details provided in paper; mixture of public datasets and curated multimodal pre-training corpora.

---

*Date read: 2026-04-11*
