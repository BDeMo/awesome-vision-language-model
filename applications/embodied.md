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

### 4.1 Concrete RL Methods for VLA

**PPO for VLA**: Proximal Policy Optimization remains a workhorse, but adapting it to continuous action spaces (joint torques, end-effector velocities) requires careful action distribution parameterization (e.g., Gaussian policies with learned variance) and clipping strategies tuned for high-dimensional outputs.

**RLHF Transfer to Robotics**: Human preference models originally developed for language are being adapted to rank trajectory quality. Annotators compare paired rollouts on criteria such as smoothness, task completion, and efficiency. The resulting reward model replaces hand-crafted reward functions and generalizes better across task variations.

**Reward Shaping for Manipulation**: Sparse success/failure signals make RL training prohibitively slow. Practical approaches include:
- Dense distance-based rewards (end-effector to target)
- Sub-goal decomposition with intermediate rewards
- Curriculum learning that gradually reduces reward density as the policy improves

**Safety-Constrained RL**: Real-world deployment demands that exploration never triggers dangerous actions (excessive force, collisions with humans). Constrained optimization formulations (e.g., Lagrangian relaxation of cost constraints) and safe exploration shields that override unsafe actions before execution are active areas of research.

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

## 8. Sim-to-Real Transfer

The **sim-to-real gap** remains one of the central barriers to scalable robot learning. Three primary axes of mismatch exist:
1. **Physics simulation fidelity**: Contact dynamics, deformable objects, and friction models in simulators still diverge from real-world physics, causing policies that work in simulation to fail on hardware.
2. **Visual domain gap**: Rendered images differ from real camera feeds in lighting, texture, and noise characteristics.
3. **Action space mismatch**: Idealized torque/velocity commands in simulation rarely map one-to-one onto real actuator responses due to latency, backlash, and compliance.

### Key Approaches

**Domain Randomization**: Randomizing visual parameters (lighting, textures, camera pose) and physics parameters (mass, friction, damping) during training forces policies to learn invariances that transfer to the real world. This remains the simplest and most widely adopted technique.

**Sim-to-Real via Domain Adaptation**: Learning a mapping between simulated and real observations (e.g., CycleGAN-based image translation, feature-level alignment) so that a policy trained on simulated inputs can consume real inputs at deployment time.

**VR-Robo (Real-to-Sim-to-Real)**: A framework that reconstructs real-world environments in simulation, trains navigation and manipulation policies in the reconstructed scenes, and then deploys them back to the real world -- closing the loop between real data collection and simulated training.

**Hybrid Approaches**: Combining large-scale simulation pre-training with a small amount of real-world fine-tuning. The simulation phase provides broad coverage of states and tasks, while real-world fine-tuning corrects systematic sim-to-real biases. This is increasingly the default recipe for VLA deployment.

### Simulation Ecosystems

**NVIDIA Isaac Sim** and **MuJoCo** are the dominant platforms. Isaac Sim offers GPU-accelerated parallel environments and photorealistic rendering (via Omniverse), making it well-suited for visual policy training at scale. MuJoCo excels in contact-rich manipulation tasks with fast and accurate physics. Many teams use both: MuJoCo for rapid prototyping and Isaac Sim for large-scale visual domain randomization.

---

*Sources: arXiv:2601.03309, jonyzhang2023/awesome-embodied-vla-va-vln, ICCV 2025 VLA survey, NVIDIA Isaac Sim documentation, VR-Robo (arXiv)*
