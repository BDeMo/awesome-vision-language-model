# Agentic VLMs: GUI Agents, Web Agents & Computer Use

> From passive understanding to active interaction -- VLMs that see screens, plan actions, and operate software autonomously.

---

## 1. Rise of Agentic VLMs

Traditional VLMs answer questions about images. **Agentic VLMs** close the perception-action loop: they observe a screen, reason about the task, and execute actions (click, type, scroll, navigate) in real digital environments. This shift -- from understanding to acting -- mirrors the VLM-to-VLA transition in robotics (see [`embodied.md`](embodied.md)), but the action space is discrete GUI operations rather than continuous motor commands.

Key enablers:
- High-resolution visual encoders that can parse dense UI layouts (icons, text, buttons)
- Coordinate-level spatial grounding (pixel or bounding-box prediction)
- Long-context reasoning for multi-step task decomposition
- Tool-use and function-calling interfaces in foundation models

---

## 2. GUI Agents (GUI 智能体)

### 2.1 Screen Understanding Pipeline

| Capability | Description |
|---|---|
| Element detection | Locating buttons, text fields, icons, menus in a screenshot |
| Visual grounding | Mapping a natural-language instruction to a precise screen coordinate or bounding box |
| OCR integration | Reading on-screen text at arbitrary resolutions and font sizes |
| Layout parsing | Understanding spatial relationships (above, inside, next-to) between UI elements |

### 2.2 Action Space

GUI agents typically operate over a finite action vocabulary:

```
click(x, y)  |  type(text)  |  scroll(direction, amount)
hover(x, y)  |  press(key)  |  navigate(url)
drag(x1,y1 -> x2,y2)  |  wait(seconds)
```

### 2.3 Key Models

| Model | Scale | Highlights |
|---|---|---|
| **CogAgent** | 18B | Dual-encoder (low-res + high-res at 1120x1120); CVPR 2024 Highlight (top 3%); CogAgent-9B released Dec 2024 with improved GUI perception |
| **SeeClick** | ~7B | Built on Qwen-VL; ACL 2024; surpassed CogAgent on GUI element grounding with a smaller model |
| **ShowUI** | 2B | CVPR 2025; Vision-Language-Action model; UI-Guided Visual Token Selection reduces redundant tokens; most lightweight SOTA |
| **Qwen2.5-VL** | 7B/72B | Native coordinate understanding and visual grounding; backbone for GUI-Actor (attention-based coordinate-free grounding) |
| **STEP3-VL** | 10B | 92.61% on ScreenSpot-V2; Parallel Coordinated Reasoning (PaCoRe) aggregates 16 parallel visual explorations; 128K effective context |
| **GUI-Actor** | 7B | Microsoft; NeurIPS 2025; attention-based action head on Qwen2.5-VL; 44.6 on ScreenSpot-Pro, surpassing UI-TARS-72B |

### 2.4 Mobile GUI Agents

Mobile platforms (Android/iOS) add unique constraints: smaller screens, gesture-based input (swipe, pinch), dynamic layouts, and app-specific navigation patterns. Benchmarks like AndroidControl and MobileBench specifically target this setting.

---

## 3. Web Agents (网页智能体)

Web agents interact with live websites through browser APIs or direct DOM manipulation to complete real-world tasks such as booking flights, filling forms, and extracting information.

### 3.1 Core Capabilities

- **Browser interaction**: clicking links, filling forms, navigating tabs
- **DOM understanding**: parsing HTML structure alongside visual rendering
- **Multi-step planning**: handling login flows, pagination, confirmation dialogs
- **Error recovery**: detecting failed actions and re-planning

### 3.2 Frameworks & Benchmarks

| Framework | Description | Scale |
|---|---|---|
| **WebArena** | Containerized web environments (e-commerce, forums, CMS); 812 tasks from 241 templates | Best agents: ~55-60% success rate (Gemini 2.5 Pro); up from 14% in 2023 |
| **WebArena Verified** | Refined evaluation with type-aware comparators, backend state verification, JSON schema scoring | Addresses reproducibility issues in original WebArena |
| **Mind2Web** | Real-world tasks across 31 live website domains; tests generalization to unseen sites | Strict end-to-end completion metric |
| **Online-Mind2Web** | 300 tasks across 136 websites; 2025 update | Even Operator achieves only 61% success rate |

---

## 4. Computer Use (计算机操作)

Computer use extends GUI agents to full OS-level interaction -- file management, application switching, terminal commands, and cross-application workflows.

### 4.1 Commercial Systems

| System | Approach |
|---|---|
| **Claude Computer Use** | Screenshot-analyze-act loop; mouse + keyboard control; beta since Oct 2024; tool version `computer-use-2025-01-24` supports Sonnet/Opus/Haiku |
| **GPT-4o + tool use** | Function-calling interface for structured tool invocation; increasingly used in agentic pipelines |
| **Gemini + Project Mariner** | Google's browser-use agent exploring web and desktop interaction |

### 4.2 OSWorld Benchmark

OSWorld (NeurIPS 2024) benchmarks open-ended computer tasks in real VM environments:

| System | Success Rate | Notes |
|---|---|---|
| Human baseline | 72.36% | From original study |
| Agent S (Simular) | 72.6% | First to exceed human baseline (Dec 2025); uses Behavior Best-of-N |
| CoACT-1 | 60.76% | Top agentic framework tier |
| Claude 3.7 (raw) | 28.0% | 100 steps; Feb 2025 |
| Agent S2 + Claude 3.7 | 34.5% | 50 steps; agentic wrapper improves raw model |

**OSWorld-Verified** (2025) improved infrastructure (AWS, 50x parallelization) and addressed 300+ evaluation issues from the original benchmark.

---

## 5. Architecture Requirements

Building effective agentic VLMs demands capabilities beyond standard VLM training:

| Requirement | Why It Matters |
|---|---|
| **Precise spatial grounding** | Pixel-level coordinate prediction for click targets; sub-element accuracy (e.g., a specific radio button, not the label next to it) |
| **Sequential action planning** | Multi-step reasoning: "first click search bar, type query, press enter, scroll to result, click link" |
| **Error detection & recovery** | Recognizing when an action failed (page didn't load, wrong element clicked) and re-planning |
| **Long-horizon decomposition** | Breaking "book the cheapest flight from A to B next Tuesday" into 10-15 atomic actions |
| **State tracking** | Maintaining memory of what has been done, what the current screen shows, and what remains |
| **Resolution flexibility** | Handling diverse screen sizes (mobile 375px to desktop 4K) without losing grounding accuracy |

Architectural patterns that address these needs:
- **Dual-encoder designs** (CogAgent): separate high-res and low-res processing paths
- **Attention-based action heads** (GUI-Actor): coordinate-free grounding via attention maps
- **Visual token selection** (ShowUI): prune redundant visual tokens from UI screenshots
- **Parallel reasoning** (STEP3-VL PaCoRe): aggregate evidence from multiple visual explorations

---

## 6. Relationship to Embodied AI

Agentic VLMs and Embodied VLAs (see [`embodied.md`](embodied.md)) share the same fundamental principle:

```
Perception (VLM)  -->  Reasoning  -->  Action
```

| Dimension | GUI/Web Agents | Embodied VLA |
|---|---|---|
| Action space | Discrete (click, type, scroll) | Continuous (joint torques, end-effector poses) |
| Environment | Digital screens, DOM, OS | Physical world, 3D space |
| Feedback latency | Milliseconds (screen refresh) | Real-time (10-100 Hz control loop) |
| Safety cost of errors | Low (undo, refresh) | High (physical damage, irreversible) |
| Spatial grounding | 2D pixel coordinates | 3D spatial coordinates + depth |

The transfer of techniques is bidirectional: embodied models borrow UI-style action planning; GUI agents adopt embodied concepts like state estimation and trajectory optimization.

---

## 7. Key Benchmarks

| Benchmark | Domain | Metric | SOTA (approx.) |
|---|---|---|---|
| **ScreenSpot-V2** | GUI element grounding | Accuracy | 92.61% (STEP3-VL) |
| **ScreenSpot-Pro** | Professional high-res GUI grounding | Accuracy | 44.6 (GUI-Actor-7B) |
| **SGP-Bench** | Symbolic graphics program understanding | Multi-discipline reasoning | ICLR 2025 Spotlight |
| **WebArena** | Web task completion | Task success rate | ~55-60% |
| **OSWorld** | Desktop computer use | Task success rate | 72.6% (Agent S) |
| **AndroidControl** | Mobile GUI control | Action accuracy | Active benchmark; Curated version in 2025 |
| **MobileBench** | Mobile agent evaluation (Chinese apps) | Task completion | 1080 tasks across 80 apps |
| **Mind2Web** | Live website interaction | End-to-end success | ~61% (Operator) |

---

## 8. Open Questions

1. **Generalization across UI frameworks**: Models trained on web UIs struggle with native desktop apps; mobile-trained agents fail on unusual layouts. Cross-platform transfer remains unsolved.

2. **Safety in autonomous agents**: An agent that can click "send," "delete," or "purchase" needs robust guardrails. Current approaches rely on human-in-the-loop confirmation, but this limits autonomy.

3. **Long-horizon reliability**: Success rates drop sharply as task length increases. A 90% per-step accuracy over 15 steps yields only ~21% end-to-end success. Error compounding is the central challenge.

4. **Evaluation on live environments**: Static benchmarks become stale as websites and apps update. Online benchmarks (Online-Mind2Web, WebArena Verified) attempt to address this but introduce reproducibility challenges.

5. **Efficient visual processing**: UI screenshots contain massive redundancy (large uniform backgrounds, repeated elements). Token-efficient architectures (ShowUI, PaCoRe) are early steps, but the compute cost of high-resolution multi-step interaction remains high.

6. **Privacy and security**: Screen-reading agents may observe sensitive information (passwords, financial data, personal messages). Architectures that separate observation from action authorization are needed.

---

*Sources: CogAgent (CVPR 2024), SeeClick (ACL 2024), ShowUI (CVPR 2025), GUI-Actor (NeurIPS 2025), STEP3-VL (StepFun AI), OSWorld (NeurIPS 2024), WebArena, Mind2Web*
