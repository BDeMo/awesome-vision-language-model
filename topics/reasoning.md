# Multimodal Reasoning: MCoT and Test-Time Scaling

> Based on Awesome-MCoT (arXiv:2503.12605) and related work from CVPR/NeurIPS/ICLR 2025.

---

## 1. Taxonomy (from Awesome-MCoT Survey)

### By Data Modality
- Image CoT (most mature)
- Video CoT
- 3D CoT (spatial reasoning)
- Audio & Speech CoT
- Table & Chart CoT
- Cross-modal CoT

### By Methodology

```
MCoT Methodologies
├── Rationale Construction
│   ├── Distillation (large model generates CoT → small model SFT)
│   └── Synthetic data generation
├── Structural Reasoning
│   ├── Tree-of-Thought
│   ├── Graph-of-Thought
│   └── MCTS (Monte Carlo Tree Search)
├── Information Enhancing
│   ├── External tool invocation (VTool-R1)
│   ├── Retrieval augmentation
│   └── Visual perception pre-processing (PEARL)
├── Objective Granularity
│   ├── Outcome Reward
│   └── Process Reward (PRM)
├── Multimodal Rationale
│   └── Visual tokens as intermediate reasoning steps
└── Test-Time Scaling
    ├── Best-of-N + PRM
    ├── MCTS
    └── Parallel CoT (PaCoRe)
```

---

## 2. Core Methods in Detail

### 2.1 Transfer from LLM Reasoning to VLM Reasoning

The success of works like DeepSeek-R1 on pure text reasoning has triggered a wave of transferring RLVR to VLMs:

| Work | Model Scale | Key Contribution |
|---|---|---|
| VLM-R1 (arXiv:2504.07615) | 7B | Stable and generalizable R1-style VLM |
| Vision-R1 (arXiv:2503.06749) | 7B | Incentivizing reasoning in multimodal LLMs |
| R1-Zero's Aha Moment (arXiv:2503.05132) | 2B | Emergent visual reasoning in non-SFT models, key ablations |
| LMM-R1 (arXiv:2503.07536) | 3B | Two-stage rule-based RL, strong reasoning at very small scale |
| G1 (arXiv:2505.13426) | General | Bootstrapping perception and reasoning capabilities |

**Key ablation (R1-Zero)**: Applying RLVR directly to a 2B non-SFT model produced emergent behavior in visual reasoning analogous to the "aha moment" in language models, demonstrating that RLVR does not necessarily require large-scale SFT warm-up.

### 2.2 Perception-Reasoning Synergy (PEARL)

**Core insight**: Traditional RLVR verifies the final answer but ignores whether the reasoning chain is built on correct perception.

**Experimental evidence**: Forcing alignment of reasoning chains built on incorrect perception to correct answers reinforces the model to produce "superficially correct but perceptually wrong" outputs -- a form of reward hacking.

**PEARL design**:
```
Each reasoning instance → Generate Perception Checklist (set of perception sub-questions)
                              ↓
                         Verify perception sub-questions (R_perception)
                              ↓ Perception correct?
                        Yes → Continue reasoning, obtain R_reasoning
                        No  → Reject policy update (perception gating)
```

### 2.3 Critic-in-the-Loop (Critic-V, CVPR 2025)

**Design**: An independent Critic VLM provides natural language feedback rather than scalar rewards.

```
Reasoner VLM → Generates reasoning chain
Critic VLM  → Identifies fine-grained errors and logical inconsistencies
             → Natural language feedback → Updates the Reasoner
```

**Advantage**: Natural language feedback can capture subtle errors in reasoning chains that scalar rewards cannot.

**Results**: Consistent performance improvements on Qwen2-VL-7B and DeepSeek-VL-7B across 23 out of 24 comparative experiments.

### 2.4 VTool-R1: Visual Tool-Augmented Reasoning

VLMs Learn to Think with Images via RL on Multimodal Tool Use (2025)

**Core idea**: Enable VLMs to strategically invoke visual tools (edge detection, OCR, crop-and-zoom, etc.) within the reasoning chain, integrating visual tools into the RL framework's reward function.

---

## 3. Multimodal CoT Benchmarks

### By Evaluation Type

**Evaluation without rationale**:
- MMMU (university-level multi-discipline)
- MathVista (visual math reasoning)
- MathVerse (math scene graph understanding)
- MathVision (complex visual math)
- BLINK (visual perception capability evaluation)

**Evaluation with rationale**:
- ProcessBench (correctness of reasoning steps)
- VisualPRM-Bench (visual process reward model evaluation)

**Reasoning training datasets**:
- MAmmoTH-VL (large-scale instruction tuning + reasoning)
- LLaVA-CoT dataset (step-by-step visual reasoning)

---

## 4. Test-Time Scaling Methods Overview

### 4.1 Best-of-N (BoN)

The simplest TTS: sample N reasoning chains, score them with a PRM or ORM, and select the best one.

**VisualPRM (InternVL team)**: A PRM designed specifically for visual reasoning processes, with step-level scoring.

### 4.2 MCTS (Monte Carlo Tree Search)

```
MCTS-Automated Structured Thinking (2025)
  └─ Uses MCTS to construct a reasoning tree
  └─ Each node evaluates the potential value of successor nodes
  └─ Reasoning path is guided by tree search
```

**Limitation**: High computational cost, difficult to deploy in practice.

### 4.3 Parallel CoT (PaCoRe, STEP3-VL)

```
Generate K visual hypotheses in parallel (based on different reasoning entry points)
    ↓
Cross-check (verify mutual consistency)
    ↓
Synthesize (combine into a final answer)
```

**STEP3-VL achieves 94.43% on AIME2025 (10B parameters)**, which is the current SOTA among small-parameter models.

### 4.4 Deep Thinking (Explicit Step Decomposition)

InternVL3.5, STEP3-VL, etc.: Activate Thinking mode to guide the model in decomposing complex problems into logical steps, verifying intermediate conclusions before producing the final answer. Similar to o1/o3-style internal reasoning.

---

## 5. Application Domains

### Reasoning in Embodied AI

- SpatialCoT: Coordinate alignment + CoT for embodied task planning
- EmbodiedGPT: Vision-language pretraining via embodied reasoning chains
- Memory-Driven Multimodal CoT: Memory-driven reasoning for long-horizon task planning

### Autonomous Driving

- PKRD-CoT: Unified CoT prompting for multimodal LLMs in autonomous driving
- Unified reasoning framework supporting perception, planning, and decision-making

### Medical

- MCoT for medical imaging diagnostic reasoning chain generation
- Requires interpretable reasoning chains with traceable steps

---

## 6. Current Limitations

1. **Hard ceiling of basic visual perception** (BABYVISION):
   - Current SOTA models (Gemini3-Pro-Preview) achieve only 49.7%, while adult humans reach 94.1%
   - Four categories of systematic failure: fine-grained textures, identity tracking, 3D imagination, abstract pattern induction
   - RLVR can improve spatial/pattern tasks but is ineffective for visual tracking

2. **The synergy dilemma between CoT and RL (The Synergy Dilemma)**:
   - Long-CoT SFT and RLVR are not always complementary
   - Excessively long SFT CoT can reduce RL exploration efficiency
   - Finding the optimal combination point between the two is necessary

3. **Verifiability challenges in multimodal CoT**:
   - Math/science answers are easy to verify (programmatically checkable)
   - Open-ended visual reasoning (e.g., art interpretation, emotion inference) is difficult to design verifiable rewards for

---

*Sources: arXiv:2503.12605, yaotingwangofficial/Awesome-MCoT, arXiv:2511.18437 (PEARL)*
