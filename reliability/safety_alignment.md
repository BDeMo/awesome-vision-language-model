# Multimodal Safety and Alignment

> "The visual modality opens an entire new attack surface that text-only safety alignment was never designed to handle."

---

## 1. Why Multimodal Safety Differs from Text-Only Safety

Text-based LLMs are typically aligned through RLHF on textual inputs alone. Adding a visual encoder fundamentally changes the threat model:

| Dimension | Text-Only LLM | Vision-Language Model |
|---|---|---|
| Input surface | Token sequences | Tokens + continuous pixel space |
| Safety filters | Keyword / semantic matching | Easily bypassed via images |
| Adversarial cost | Discrete optimization (hard) | Gradient-based pixel perturbation (easier) |
| Attack interpretability | Human-readable prompts | Imperceptible image perturbations |

**Images as attack vectors.** Typographic attacks render harmful instructions as text within an image, bypassing text-level safety classifiers entirely. Adversarial patches (对抗性补丁) add optimized pixel perturbations that shift model behavior while remaining invisible to humans.

**Cross-modal jailbreaking (跨模态越狱).** Even when the LLM backbone has been safety-aligned, the visual pathway can inject semantics that the text filter never sees, effectively creating an unmonitored side-channel into the language decoder.

---

## 2. Attack Taxonomy

### 2.1 Visual Adversarial Examples

Imperceptible perturbations are added to input images via gradient-based optimization (e.g., PGD, AutoAttack) targeting the visual encoder. These can cause the model to produce harmful, incorrect, or attacker-chosen outputs while the image looks unchanged to humans.

### 2.2 Typographic Attacks

Harmful instructions are rendered as text within an image (e.g., white text on a photo). The visual encoder reads the embedded text, but text-level safety filters see only the benign accompanying prompt. **FigStep** (Gong et al., arXiv 2311.05608, AAAI 2025 Oral) demonstrated an average 82.5% attack success rate across six open-source LVLMs using this technique.

### 2.3 Cross-Modal Prompt Injection

Attack semantics are distributed across modalities so that neither the image nor the text alone appears harmful, but their combination triggers unsafe behavior. This exploits the fusion stage where visual and textual representations are merged.

### 2.4 Multimodal Jailbreaking Techniques

| Technique | Modality | Key Idea |
|---|---|---|
| FigStep | Visual (typographic) | Render prohibited text as image |
| Visual adversarial perturbation | Visual (pixel) | Optimize pixels to override safety alignment |
| Bi-modal adversarial prompt | Visual + Textual | Joint optimization across both modalities |
| Scenario hypnosis | Visual + Textual | Use visual context to set up role-play jailbreak |
| Compositional attack | Visual + Textual | Split harmful request across image and text |

---

## 3. Defense and Alignment Methods

### 3.1 RLHF / DPO for Multimodal Safety

- **RLHF-V** (Yu et al., CVPR 2024): Introduces dense direct preference optimization (DDPO) over fine-grained correctional human feedback, showing that vanilla DPO can degrade multimodal performance.
- **SPA-VL** (Zhang et al., CVPR 2025): A comprehensive safety preference alignment dataset for VLMs, providing paired safe/unsafe responses for RLHF training.
- **Adversary-Aware DPO** (arXiv 2502.11455): Integrates adversarial training into DPO, generating adversarial visual inputs during preference optimization to improve robustness.

### 3.2 Safety-Tuned Visual Encoders

Rather than relying solely on the LLM backbone for safety, some approaches fine-tune the vision encoder itself to suppress harmful visual features before they reach the language model. Techniques include contrastive safety objectives and safety-aware adapter layers (安全感知适配器).

### 3.3 Output Filtering and Guardrails

Post-generation defenses include:
- **AdaShield**: Adaptive shield prompting that dynamically adjusts system prompts based on detected attack structure.
- Classifier-based output filtering using dedicated safety models.
- Multi-stage pipelines: input screening, generation-time monitoring, and output validation.

### 3.4 Red-Teaming Methodologies for VLMs

Systematic red-teaming involves both automated adversarial generation and human expert evaluation. The RTVLM framework (Li et al., ACL Findings 2024) demonstrated that applying SFT on red-teaming data improved LLaVA-v1.5 safety by 10% on the RTVLM test set and 13% on MM-Hal without degrading general capability.

---

## 4. Key Benchmarks

| Benchmark | Scale | Focus | Venue |
|---|---|---|---|
| **MM-SafetyBench** | 5,040 pairs, 13 scenarios | Image-based safety evaluation across 12+ MLLMs | ECCV 2024 |
| **VLSafe** | 5,874 samples | Safety and quality via iterative refinement on COCO | -- |
| **RTVLM** | 5,200 samples, 10 subtasks | Red-teaming across faithfulness, privacy, safety, fairness | ACL Findings 2024 |
| **FigStep** | Typographic jailbreak suite | Typographic visual prompt attack success rate | AAAI 2025 |
| **VLSBench** | 2,200 pairs | Visual safety information leakage (VSIL) detection | arXiv 2411.19939 |

MM-SafetyBench revealed that even safety-aligned MLLMs are susceptible to image-based manipulation, with query-relevant images acting as if the text query itself were malicious.

---

## 5. Safety in Agentic Settings

> See also: [Agentic VLM](../applications/agentic_vlm.md) for broader discussion of autonomous visual agents.

When VLMs operate as autonomous agents (自主智能体) interacting with real-world environments -- browsing the web, controlling GUIs, executing code -- safety failures have direct consequences beyond text generation:

- **Real-world impact.** An agent that misinterprets a visual prompt injection on a webpage could execute unauthorized purchases, leak private data, or modify system settings.
- **Permission boundaries (权限边界).** Agentic VLMs require explicit permission scoping: which actions can be taken autonomously vs. which require human confirmation.
- **Sandboxing.** Execution environments must be isolated so that adversarial visual inputs cannot escalate agent privileges or access sensitive resources.
- **Cascading failures.** In multi-step agent pipelines, a single adversarial image early in the chain can corrupt all downstream reasoning and actions.

---

## 6. Open Questions

**Robustness vs. helpfulness trade-off (鲁棒性与有用性的权衡).** Aggressive safety filtering reduces attack success but also degrades performance on benign queries. Finding the Pareto frontier remains an open challenge -- SPA-VL and RLHF-V represent early attempts at balancing these objectives.

**Multilingual safety (多语言安全).** Most safety benchmarks and alignment data are English-centric. Attacks that embed instructions in low-resource languages within images are largely unstudied.

**Emerging attack vectors.** As VLMs gain new capabilities (video understanding, 3D scene parsing, tool use), each new modality introduces unexplored attack surfaces. Video-based attacks and audio-visual jailbreaks are early-stage but growing research directions.

**Transferability.** Adversarial examples crafted for one VLM often transfer to others due to shared visual encoder architectures (e.g., CLIP-based). This makes black-box attacks practical and defense harder.

**Evaluation methodology.** Current benchmarks measure attack success rate (ASR), but the field lacks standardized metrics for defense robustness that account for both safety and utility simultaneously.

---

## References

- Liu et al., "MM-SafetyBench: A Benchmark for Safety Evaluation of Multimodal Large Language Models," ECCV 2024. arXiv:2311.17600
- Gong et al., "FigStep: Jailbreaking Large Vision-Language Models via Typographic Visual Prompts," AAAI 2025. arXiv:2311.05608
- Li et al., "Red Teaming Visual Language Models," ACL Findings 2024. arXiv:2401.12915
- Yu et al., "RLHF-V: Towards Trustworthy MLLMs via Behavior Alignment from Fine-grained Correctional Human Feedback," CVPR 2024
- Zhang et al., "SPA-VL: A Comprehensive Safety Preference Alignment Dataset for Vision Language Model," CVPR 2025. arXiv:2406.12030
- "Adversary-Aware DPO: Enhancing Safety Alignment in Vision Language Models via Adversarial Training," arXiv:2502.11455
- "VLSBench: Unveiling Visual Leakage in Multimodal Safety," arXiv:2411.19939
- Liu et al., "A Survey of Safety on Large Vision-Language Models," arXiv:2502.14881
