# Hallucination and Reward Models

---

## 1. Root Causes of Hallucination

### 1.1 Perception Hallucination

**Cause**: Insufficient precision in visual encoding, leading the model to produce incorrect representations of image content.

**Manifestations**:
- Object hallucination (non-existent objects described as present)
- Attribute hallucination (errors in color, size, quantity)
- Relation hallucination (incorrect spatial relationship descriptions)

**Typical Benchmarks**:
- POPE (Polling-based Object Probing Evaluation)
- HallusionBench
- AMBER

### 1.2 Reasoning Chain Hallucination

**Cause**: Perception is correct, but the reasoning chain introduces knowledge unrelated to the visual content (overly strong LLM priors).

**Experimental evidence from PEARL**: RLVR training reinforces the pattern of "producing correct answers from incorrect perception," i.e., reward hacking -- when the model can guess the answer without relying on visual perception, perception accuracy actually declines.

### 1.3 Reward Model Hallucination (Reward Hacking)

**Cause**: Insufficient accuracy of the reward model itself, which gets exploited by the policy.

**VL-RewardBench data**:
| Model | Accuracy |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| Qwen2-VL-72B | 43.0% |
| LLaMA-3.2-90B | 53.9% |

**Implication**: The policy's upper bound is constrained by the reward model. When the reward model has only 65% accuracy, a significant proportion of "improvements" produced by RLVR are overfitting to the reward model rather than genuine capability gains.

---

## 2. Hallucination Mitigation Methods

### 2.1 RLHF-V

**Strategy**: Fine-grained Correctional Human Feedback.

Compared to standard RLHF (holistic preference), RLHF-V annotates each detailed error separately, providing more precise alignment signals.

**Reference**: Collected in the BradyFU repository; related work from CVPR/NeurIPS.

### 2.2 OPERA (Over-Trust Penalty)

**Strategy**: Applies a penalty for attention over-concentration on a few anchor tokens (Over-Trust Penalty), combined with Retrospection-Allocation to revisit earlier content during generation.

**Rationale**: Hallucinations often stem from the model overly relying on a few high-attention tokens (e.g., function words like "in the image," "this is") while neglecting actual visual evidence.

### 2.3 AGLA (Assembly of Global and Local Attention)

**Strategy**: Combines global attention (overall context) with local attention (detail perception) to mitigate object hallucination caused by uneven attention distribution.

### 2.4 Look Twice Before You Answer

**Strategy**: Memory-Space Visual Retracing. Explicitly retraces visual information before generating an answer, reducing hallucinations caused by memory decay.

### 2.5 Latent Space Steering (ICLR 2025)

**Strategy**: Through activation steering, pushes the model's hidden representations toward a more "visually faithful" direction during inference.

**Effect**: No fine-tuning required; directly intervenes at inference time to reduce hallucination rates.

**Reference**: Collected in ziansu/awesome-llm-steering.

---

## 3. VL-Reward Model (VL-GenRM)

### 3.1 Current Design

VL-GenRM receives a (question, image, model output) triplet and outputs a quality score or preference judgment for the output.

**Two forms**:
- **Scalar reward**: A single numerical value used for RL updates
- **Natural language critique** (Critic-V): Natural language feedback, more fine-grained but more complex

### 3.2 Key Findings from VL-RewardBench

1. **Universal weakness**: Whether open-source or closed-source, all VL-GenRMs have significantly lower accuracy than expected.
2. **Correlation**: VL-RewardBench scores correlate with MMMU-Pro (Best-of-N sampling) at Pearson r > 0.9 -- reward model quality directly determines the TTS ceiling.
3. **Three core insights**:
   - Visual hallucination detection is the hardest subtask
   - Complex reasoning requires a stronger reward model than simple VQA
   - Dataset scale cannot substitute for data quality

### 3.3 Directions for Improvement

Three research tracks for current VL-GenRM:

**Track 1: Better training data**
High-quality chosen/rejected pairs covering more types of visual hallucination and reasoning error patterns.

**Track 2: Process Reward Models (PRM)**
Score each step of the reasoning chain, not just the final answer. VisualPRM (InternVL team) is currently the most complete visual PRM implementation.

**Track 3: Decoupling perception reward from reasoning reward** (PEARL approach)
Decouple perception verification from reasoning verification, model them separately, and avoid signal confusion between the two.

---

## 4. Spatial Reasoning Hallucination (Special Type)

Systematic issues revealed by the MINDCUBE Benchmark:

**Task**: Build spatial mental models from limited viewpoints.
- Positional representation (cognitive mapping)
- Perspective understanding (perspective-taking)
- Dynamic simulation (mental simulation)

**Results**: Current SOTA VLMs perform only slightly better than random guessing.

**Root cause**: Current VLMs excel at recognizing objects in images but cannot construct 3D spatial models mentally (lacking spatial imagination). This is not hallucination in the traditional sense, but a more fundamental cognitive deficit.

---

## 5. Hallucination in Industrial Anomaly Detection

MMAD (ICLR 2025): A comprehensive benchmark for multimodal LLM industrial anomaly detection.

**Challenge**: Subtle anomalies in industrial settings (scratches, deformations, color deviations) require high-precision perception, where VLM hallucinations carry extremely high costs.

**Current state**: Specialized small models (combining OCR + rules) still outperform end-to-end large models in accuracy and reliability.

---

## 6. Key Paper List

| Paper | Venue | Contribution |
|---|---|---|
| RLHF-V | NeurIPS | Fine-grained correctional feedback |
| OPERA | CVPR 2024 | Over-trust penalty + retrospection-allocation |
| AGLA | - | Global-local attention assembly |
| VL-RewardBench | CVPR 2025 | Comprehensive VL reward model evaluation |
| PEARL | arXiv:2511.18437 | Perception-gated RLVR |
| Reducing Hallucinations via Latent Steering | ICLR 2025 | Activation space intervention |
| Critic-V | CVPR 2025 | Natural language critic feedback |
| MMAD | ICLR 2025 | Industrial anomaly detection benchmark |
| MINDCUBE | ICCV 2025 | Spatial reasoning deficit benchmark |

---

*Sources: BradyFU/Awesome-Multimodal-Large-Language-Models, VL-RewardBench, arXiv:2511.18437*
