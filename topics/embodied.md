# Embodied VLM / VLA

> Covers Vision-Language-Action models, embodied reasoning, robotic manipulation, and navigation.
> Based on jonyzhang2023/awesome-embodied-vla-va-vln.

---

## 1. VLM-to-VLA Transfer Bottleneck

**Core finding** (VLM4VLA, arXiv:2601.03309, ICLR 2026):

> The visual module (not the language module) is the primary performance bottleneck when transferring VLMs to VLAs.

**Specific conclusions**:
1. VLM initialization consistently improves VLA, but VLM visual capability does not equal embodied control capability
2. Improving VLM performance on embodied-specific skills (embodied QA, visual pointing, depth estimation) **does not guarantee** downstream control performance improvement
3. Injecting control-related supervisory signals into the visual encoder yields stable gains, even when the encoder is frozen during fine-tuning

**Implication**: There is a significant domain gap between VLM pretraining objectives (semantic understanding) and embodied control requirements (low-latency precise localization, continuous action prediction).

---

## 2. VLA Architecture Evolution

### 2.1 Early Paradigm

```
Perception → Planning → Control (three-stage separation)
Pros: interpretable; Cons: weak modality alignment, error accumulation
```

### 2.2 LLM-as-Semantic-Intermediary

VLM as semantic intermediary: understand instructions → generate high-level semantic action descriptions → low-level controller executes.

### 2.3 End-to-End VLA (Current Mainstream)

```
VLM backbone (understands visual + language instructions)
    ↓ Directly generates Action Tokens
Robot actuator
```

**Pros**: End-to-end alignment, reduced information loss
**Challenges**: Action token representation (continuous vs. discrete), dataset scale

### 2.4 Hybrid Architecture (Latest Trend)

**HybridVLA (7B)**: Diffusion head (smooth continuous trajectories) + AR head (reasoning chain) within a unified framework.

**Fast-in-Slow** (Kahneman dual-system theory):
```
Slow system (VLM backbone): high-level reasoning, cognitively rich
Fast system (low-latency execution module): real-time response
```

**RationalVLA**: Connects VL reasoning to low-level manipulation policies through learnable latent embeddings, filtering infeasible instructions.

---

## 3. Key Models 2025--2026

| Model | Institution | Contribution |
|---|---|---|
| OmniVLA | Microsoft Research | Multi-sensor fusion VLA (RGB + Depth + Force) |
| pi0.6 | Physical Intelligence | Continuous learning from real-world experience |
| VLA-0 | NVIDIA | Zero modification, directly converts VLM to SOTA VLA |
| GraspVLA | CoRL 2025 | Grasping foundation model pretrained on 1 billion synthetic action data |
| GR-3 | ByteDance Seed | General dexterous manipulation |
| UniVLA | - | Unified vision-language-action framework |
| Vlaser | ICLR 2026 | Based on InternVL3 SFT, focused on embodied reasoning |

---

## 4. Reinforcement Learning in VLA

**Advantages of RL + VLA**:
- Can learn from interaction (no need for large amounts of demonstration data)
- Adapts to new tasks and environments
- Integrates human feedback (RLHF approach transferred to robotics)

**Current challenges**:
- Real robot interaction data is scarce and expensive
- Reward function design is difficult (sparse rewards)
- Safety constraints (high cost of exploration in the real world)

**Cosmos-Reason1-7B** (NVIDIA): A 7B VLM specialized for embodied reasoning.

---

## 5. Visual-Language Navigation (VLN)

| Direction | Representative Work |
|---|---|
| Semantic map navigation | Multimodal Spatial Language Maps for Robot Navigation |
| Legged robots | NaVILA (RSS 2025): Vision-language-action model for legged robot navigation |
| Real-time navigation | VL-Nav: Real-time vision-language navigation with spatial reasoning |
| Training-free retrieval | TRAVEL: Training-Free Retrieval and Alignment for VLN |
| UAV | OpenFly: Large-scale aerial VLN benchmark |
| Sim-to-Real | VR-Robo: Real-to-Sim-to-Real framework for visual robot navigation |

---

## 6. Data Challenges in Embodied Settings

**Potential of synthetic data**:
- GraspVLA uses 1 billion synthetic action data for pretraining, demonstrating the viability of synthetic data for robotic tasks
- However, the sim-to-real gap remains significant

**Embodied reasoning datasets (Vlaser's approach)**:
- Out-of-domain (OOD) embodied reasoning data
- Spatial understanding data
- Visual grounding data
- Embodied QA data

Different data type combinations produce different transfer effects; grounding data yields the strongest positive transfer for control performance.

---

## 7. Open Questions

1. **Visual encoder pretraining objectives**: Current VLM visual pretraining (contrastive, caption) does not align with embodied control requirements (precise spatial positions, depth, contact points). Is a dedicated embodied visual pretraining objective needed?

2. **Continuous action representation**: Discrete tokens from AR models struggle to represent smooth continuous actions. Diffusion heads (HybridVLA) are the current solution but add architectural complexity.

3. **Long-horizon planning vs. short-horizon execution**: The tension between high-level CoT planning (requiring reasoning time) and real-time action execution (requiring low latency). Fast-in-Slow is an engineering solution, but the theoretical foundations remain unclear.

---

*Sources: arXiv:2601.03309, jonyzhang2023/awesome-embodied-vla-va-vln, ICCV 2025 VLA survey*
