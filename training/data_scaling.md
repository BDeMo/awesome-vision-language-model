# Data Curation and Scaling for VLMs

> Covers pre-training data composition, data scaling laws, synthetic data generation, quality filtering, and curriculum learning strategies for vision-language models.

---

## 1. Data as a First-Class Citizen in VLM Training

Modern VLMs rely on massive, heterogeneous data spanning multiple modalities. The composition and scale of training data often matter more than architectural innovations.

| Data Type | Examples | Typical Scale |
|---|---|---|
| Image-text pairs (图文对) | LAION-5B, DataComp-1B, CC12M | 1B--12B pairs |
| Interleaved documents (交错图文) | MMC4, OBELISC, Wanjuan | 100M--1B documents |
| Video-text | WebVid-10M, InternVid, Panda-70M | 10M--200M clips |
| OCR / document data | IIT-CDIP, DocVQA corpora | 10M--100M pages |
| Grounding annotations (定位标注) | RefCOCO, GoldG, Flickr30k Entities | 1M--50M boxes |

### 1.1 Data Scaling Laws for Multimodal Models

SAIL-VL (ByteDance, 2025) demonstrates logarithmic data-size scaling laws for VLMs: as pre-training data scales exponentially (up to 655B tokens), benchmark performance grows linearly. This mirrors text-only scaling laws but introduces a new variable -- the **multimodal data mix ratio**.

InternVL3 empirically identifies a **1:3 language-to-multimodal ratio** (~50B text tokens + ~150B multimodal tokens) as the sweet spot for joint optimization across unimodal and multimodal benchmarks.

---

## 2. Pre-training Data Strategies

### 2.1 InternVL3: Native Multimodal Pre-training

InternVL3 adopts **native multimodal pre-training** (原生多模态预训练), interleaving image-text, video-text, and pure-text corpora in a single stage rather than adapting a frozen text-only LLM.

- **Two-stage ratio search**: first optimize sampling ratios within each modality independently, then combine under a fixed total token budget.
- **Joint optimization**: eliminates the need for bridging modules or post-hoc alignment procedures.
- Total training budget: ~200B tokens (50B language + 150B multimodal).

### 2.2 Qwen2.5-VL: Fine-Grained Perception Data

Qwen2.5-VL scales its pre-training corpus from 1.2T tokens (Qwen2-VL) to **~4.1T tokens**, with several data innovations:

| Data Category | Description |
|---|---|
| Image-text pairs | 1.4B pairs from LAION-en/zh, DataComp, COCO (77% English, 23% Chinese) |
| Multi-task annotations | Captioning, VQA, OCR, grounding at higher resolution (up to 448x448) |
| Document omni-parsing | Tables, charts, equations, chemical formulas formatted in HTML |
| Grounding with absolute coordinates | Real pixel coordinates preserving spatial scale and relationships |
| Agent screenshots | Mobile, web, desktop UI data for perception and decision-making |

### 2.3 Common Open Data Sources

| Dataset | Scale | Modality | Notes |
|---|---|---|---|
| LAION-5B | 5.85B pairs | Image-text | Largest open image-text dataset; partially delisted |
| DataComp-1B | 1.4B pairs | Image-text | Curated with CLIP score filtering |
| CC12M | 12M pairs | Image-text | Conceptual Captions, high quality |
| ShareGPT4V | 1.2M samples | Image-text | GPT-4V-generated detailed captions |
| MMC4 | 103M documents | Interleaved | Web-crawled interleaved image-text |
| OBELISC | 141M documents | Interleaved | Curated multimodal web documents |

---

## 3. Synthetic Data Generation (合成数据)

### 3.1 LLM/VLM-Generated Captions and QA

A dominant strategy for scaling instruction-tuning data is to use strong models (GPT-4V, Gemini, InternVL2) to generate detailed captions, multi-turn QA, and reasoning chains. SAIL-VL builds its SAIL-Caption dataset via a hundred-million-scale recaptioning pipeline, validated as the highest-quality open-source caption dataset.

### 3.2 Synthetic Preference Data for DPO/RLHF

Preference pairs (chosen vs. rejected responses) can be synthesized by:
- Sampling multiple outputs from a VLM and ranking with a reward model.
- Deliberately injecting hallucinations as rejected samples.
- Using stronger teacher models to generate preferred responses.

### 3.3 GraspVLA: Billion-Scale Synthetic Actions

GraspVLA (PKU, 2025) curates **SynGrasp-1B**, a billion-frame robotic grasping dataset generated in simulation with:
- 10,000+ object meshes from 240 categories (Objaverse).
- Photorealistic rendering with domain randomization (materials, lighting, camera views).
- Stable grasp generation (BoDex) and trajectory planning (CuRobo).

The model integrates autoregressive perception with flow-matching action generation, achieving open-vocabulary grasping generalization from sim-to-real transfer.

### 3.4 Risks of Synthetic Data

| Risk | Description |
|---|---|
| Model collapse (模型坍缩) | Recursive training on synthetic outputs causes rare patterns to vanish and distributions to converge to bland averages |
| Distributional shift | Synthetic data reflects teacher model biases, not real-world distribution |
| Error amplification | Small errors compound across generation rounds, producing nonsensical outputs |
| Reduced diversity | Generated data is less diverse than real web-crawled data |

**Mitigation**: accumulate real data alongside synthetic data, increase model diversity in the generation pipeline, use frozen models for relabeling, and apply rigorous verification and filtering.

---

## 4. Data Quality vs. Quantity

### 4.1 Quality Over Scale for SFT

Empirical evidence consistently shows that for supervised fine-tuning, **data quality matters more than scale**. A small, carefully curated SFT dataset often outperforms a much larger noisy one. SAIL-VL demonstrates that quality scaling -- training with progressively higher-complexity data -- shifts performance curves from logarithmic to near-linear growth.

### 4.2 Filtering and Deduplication

| Technique | Purpose | Tools |
|---|---|---|
| CLIP score filtering | Remove low-alignment image-text pairs | OpenCLIP, DataComp pipeline |
| Perceptual hashing (感知哈希) | Deduplicate near-identical images | pHash, dHash |
| Text quality filtering | Remove boilerplate, ads, low-info captions | FastText classifiers, heuristic rules |
| NSFW / toxicity filtering | Safety compliance | CLIP-based classifiers, detoxify |
| Resolution filtering | Remove tiny or corrupt images | Minimum 200px threshold common |

DataComp demonstrates that CLIP score filtering alone can improve downstream zero-shot accuracy by 5--10% compared to unfiltered baselines at the same data scale.

---

## 5. Curriculum Learning and Data Scheduling (课程学习)

### 5.1 Resolution Curriculum

Most VLMs adopt a low-to-high resolution training schedule:

```
Stage 1: 224x224  -->  learn basic visual concepts
Stage 2: 448x448  -->  fine-grained perception
Stage 3: Dynamic resolution (up to 4K)  -->  document/chart understanding
```

Qwen2.5-VL increases input resolution from 224x224 to 448x448 during multi-task pre-training, enabling grounding and OCR capabilities.

### 5.2 Task Curriculum (Simple to Complex)

SAIL-VL proposes **quality scaling**: training with progressively higher-complexity data across multiple stages surpasses single-stage training by a large margin. A typical progression:

1. **Basic alignment**: image-caption matching, simple VQA.
2. **Structured understanding**: OCR, chart parsing, document QA.
3. **Complex reasoning**: multi-step math, spatial reasoning, multi-image comparison.

### 5.3 Mixed-Task Training Schedules

| Strategy | Description |
|---|---|
| Fixed ratio mixing | Constant proportions across tasks throughout training |
| Dynamic reweighting | Adjust task proportions based on validation loss signals |
| Staged introduction | Add new task types at specific training checkpoints |
| Temperature-based sampling | Sample tasks with temperature to balance head/tail tasks |

InternVL3's two-stage ratio search is an instance of carefully tuning the multimodal vs. language data schedule before committing to a full training run.

---

## 6. Open Questions

| Question | Current Status |
|---|---|
| Optimal multimodal data mix ratio | Model- and scale-dependent; no universal formula. InternVL3's 1:3 is one data point |
| Data attribution (数据归因) | How to trace model behavior back to specific training examples remains unsolved |
| Multimodal data licensing | LAION partially delisted due to legal concerns; licensing frameworks lag behind data scale |
| Synthetic data ceiling | Unknown upper bound on how much synthetic data helps before diminishing returns or collapse |
| Cross-lingual data balance | Most datasets are English-centric; multilingual VLM data pipelines are underdeveloped |
| Video data scaling | Video-text pairs are orders of magnitude scarcer than image-text; efficient video data pipelines needed |

---

## References

- SAIL-VL: Scalable Vision Language Model Training via High Quality Data Curation (ACL 2025)
- InternVL3: Exploring Advanced Training and Test-Time Recipes for Open-Source Multimodal Models (arXiv 2504.10479)
- Qwen2.5-VL Technical Report (arXiv 2502.13923)
- GraspVLA: a Grasping Foundation Model Pre-trained on Billion-scale Synthetic Action Data (CoRL 2025)
- Multi-modal Synthetic Data Training and Model Collapse (arXiv 2505.08803)
- DataComp: In Search of the Next Generation of Multimodal Datasets (NeurIPS 2023)
- Scaling Laws for Native Multimodal Models (ICCV 2025)
