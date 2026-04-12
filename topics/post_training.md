# Post-Training Technical Roadmap

> Covers the full evolution chain of VLM post-training from 2024-2025: SFT → DPO/MPO → RLVR.

---

## 1. Standard Pipeline

```
Pre-Training
    │
    ▼
SFT (Supervised Fine-Tuning)
    │ Multimodal instruction-response pairs
    ▼
MPO / DPO (Preference Alignment)
    │ chosen-rejected pairs, preference optimization
    ▼
RLVR (Reinforcement Learning with Verifiable Rewards)
    │ Online sampling + verifiable reward signals
    ▼
Test-Time Scaling (Inference-time scaling)
    │ Best-of-N + VisualPRM
    ▼
[Optional] Cascade RL (Two-stage RL from InternVL3.5)
```

---

## 2. SFT: Fundamental yet Critical

**Data Quality vs. Data Scale**: For VLMs, SFT on high-quality small datasets outperforms SFT on low-quality large datasets (especially pronounced on smaller-parameter models).

**Sources**:
- Human-annotated multimodal QA pairs
- Reasoning chains distilled from larger models (LLaMA3.2-90B-Vision as teacher)
- Synthetic data (Qwen2.5-Math for math CoT generation, Qwen2.5-Coder for code reasoning)

**Three-Stage SFT (STEP3-VL's approach)**:
1. Text-dominated reasoning SFT (activate language reasoning first)
2. Multimodal integration SFT (vision-language joint alignment)
3. RLVR fine-tuning

---

## 3. MPO (Mixed Preference Optimization)

Proposed by the InternVL series, the core idea is mixing multiple preference signals:

```python
Loss = α * DPO_loss(chosen, rejected) 
     + β * contrastive_loss(pos, neg)
     + γ * SFT_loss(correct_answer)
```

**Advantages**:  
- More compatible with multi-step reasoning than pure DPO (constructing preference pairs for long-chain reasoning is difficult with DPO)
- Mixed objectives improve training stability

**Reference**: arXiv:2411.10442 (MPO original paper)

---

## 4. RLVR: Principles and Mainstream Implementations

### Core Idea

Replace human scoring with **verifiable rewards**:

- **Math/Science reasoning**: Answers can be programmatically verified (correct/incorrect)
- **Code generation**: Unit test execution results
- **Visual perception**: IoU with GT bbox, OCR recognition rate

Reward signals are unambiguous, avoiding error accumulation from reward models.

### Mainstream Algorithms

| Algorithm | Characteristics | Use Cases |
|---|---|---|
| GRPO (Group Relative Policy Optimization) | Intra-group relative rewards, no critic model needed | Most widely used, Qwen-VL series |
| GSPO | Online fine-tuning variant of GRPO | InternVL3.5 Stage 2 |
| PPO | Classic, requires value network | High computational cost |

**GRPO in brief**:
```
For the same input, sample G responses,
reward_i = r(y_i) - mean(r_j), j ∈ [1,G]
Use intra-group relative reward as advantage to update the policy
```

### InternVL3.5's Cascade RL

```
Stage 1 (MPO, offline):
  - Uses preference pairs (human- or model-generated)
  - Stable convergence, coarse-grained alignment
  - Avoids early instability of online sampling

Stage 2 (GSPO, online):
  - Online sampling of new responses
  - Fine-grained tuning, focused on reasoning chain quality
  - Relies on Stage 1's stable initialization
```

**Counter-intuitive observations in RL training** (STEP3-VL):
- Reasoning tasks: As RL iterations progress, response length first increases then decreases -- the model learns to "prune redundant exploration tokens"
- Perception tasks (e.g., grounding): Length diminishment occurs, concentrating on correct visual answers

---

## 5. The Fundamental Flaw of RLVR: Perception Blindness

**Problem** (PEARL, arXiv:2511.18437):

Existing RLVR only verifies the final textual output, completely ignoring the visual perception layer:

```
Incorrect perception → Incorrect reasoning chain → Happens to produce correct answer (reward hacking)
Correct perception → Incorrect reasoning → Incorrect answer (penalized, but perception was correct)
```

What gets reinforced is "producing the correct textual answer," not "perceiving correctly before reasoning."

**PEARL's Solution**:

```
For each reasoning QA instance:
  1. Generate a Perception Checklist (a set of verifiable perception sub-questions)
     e.g., "What color is the object in the image?" "What does the text say?"
  2. First verify perception sub-questions (obtain perception reward)
  3. Only allow policy updates when perception is correct (perception gating)
  4. On the basis of correct perception, continue reasoning and obtain reasoning reward
```

**Results**: MathVerse +9.7% (absolute).

---

## 6. Test-Time Scaling (TTS)

### Best-of-N + Process Reward Model (PRM)

```
Given question q, sample N reasoning chains {y_1, ..., y_N}
PRM scores each chain (step-level reward)
Select the highest-scoring one as the final answer
```

**VisualPRM** (InternVL team): A PRM designed specifically for visual reasoning, trained on fine-grained annotations of multi-step reasoning processes.

### Parallel Thinking (STEP3-VL's PaCoRe)

```
Generate K visual hypotheses in parallel (each based on a different reasoning path)
→ Cross-check
→ Synthesize into a final answer
```

This is essentially multi-agent-style reasoning that does not rely on a single chain and is more robust against hallucination.

### Applicability Boundaries of TTS

TTS is highly effective for **reasoning tasks** (math, science, logic); for **perception/understanding tasks** (where the model is already strong enough), it often yields no significant improvement -- the two task types follow different scaling laws.

---

## 7. The Quality Bottleneck of Reward Models

The upper bound of RLVR is constrained by reward model accuracy. Key data from VL-RewardBench:

| Model | VL-RewardBench Accuracy |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| Qwen2-VL-72B | 43.0% (near random) |
| LLaMA-3.2-90B | 53.9% |

The Pearson r between VL-GenRM scores and MMMU-Pro (Best-of-N) is > 0.9, indicating that reward model quality directly determines the TTS upper bound.  
**Conclusion**: Improving VL-GenRM may yield greater returns than improving the policy itself.

---

## 8. Key Paper List

| Paper | arXiv | Contribution |
|---|---|---|
| MPO | 2411.10442 | Mixed preference optimization, foundation of the InternVL series |
| PEARL | 2511.18437 | Perception-gated RLVR, addresses perception blindness |
| VLM-R1 | 2504.07615 | Stable R1-style VLM |
| Vision-R1 | 2503.06749 | Visual RL reasoning incentivization |
| R1-Zero's Aha Moment | 2503.05132 | Emergent visual reasoning in 2B non-SFT models |
| LMM-R1 | 2503.07536 | Strong reasoning at 3B scale, two-stage rule-based RL |
| VL-RewardBench | CVPR 2025 | VL reward model evaluation, reveals quality issues |
| Critic-V | CVPR 2025 | VLM critic providing fine-grained feedback |
| The Synergy Dilemma | 2025 | Synergy and conflict between Long-CoT SFT and RL |

---

*Sources: arXiv:2411.10442, arXiv:2511.18437, yaotingwangofficial/Awesome-MCoT, VL-RewardBench*
