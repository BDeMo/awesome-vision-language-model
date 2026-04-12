# 幻觉与奖励模型

---

## 一、幻觉的根源分类

### 1.1 感知层幻觉（Perception Hallucination）

**原因**：视觉编码不够精确，模型对图像内容产生错误表示。

**表现**：
- 对象幻觉（不存在的物体被描述为存在）
- 属性幻觉（颜色、大小、数量错误）
- 关系幻觉（空间关系描述错误）

**典型 Benchmark**：
- POPE（Polling-based Object Probing Evaluation）
- HallusionBench
- AMBER

### 1.2 推理链幻觉（Reasoning Hallucination）

**原因**：感知正确，但推理链中引入了与视觉内容无关的知识（LLM 先验过强）。

**PEARL 的实验证据**：RLVR 训练会强化"在错误感知上产生正确答案"的 pattern，即 reward hacking——模型不依赖视觉感知就能猜出答案时，感知的 accuracy 反而下降。

### 1.3 奖励模型幻觉（Reward Hacking）

**原因**：奖励模型本身的精度不足，被 policy 所利用。

**VL-RewardBench 数据**：
| 模型 | 准确率 |
|---|---|
| GPT-4o | 65.4% |
| Gemini-1.5-Pro | 62.5% |
| Qwen2-VL-72B | 43.0% |
| LLaMA-3.2-90B | 53.9% |

**含义**：policy 的上限被 reward model 限制，当 reward model 仅有 65% 的精度时，RLVR 产生的"改进"中有相当比例是对 reward model 的过拟合，而非真正的能力提升。

---

## 二、幻觉缓解方法

### 2.1 RLHF-V

**策略**：细粒度纠正性人类反馈（Fine-grained Correctional Human Feedback）。

相比普通 RLHF（整体 preference），RLHF-V 对每个细节错误分别标注，提供更精确的对齐信号。

**参考**：BradyFU 库收录，CVPR/NeurIPS 相关工作。

### 2.2 OPERA（Over-Trust Penalty）

**策略**：对注意力过度集中于少数 anchor token 的现象施加惩罚（Over-Trust Penalty），配合 Retrospection-Allocation 在生成时回顾早期内容。

**原理**：幻觉往往源于模型过度依赖某几个高注意力 token（如"图中"、"这是"），而忽略了实际视觉证据。

### 2.3 AGLA（Assembly of Global and Local Attention）

**策略**：结合全局注意力（整体语境）与局部注意力（细节感知），缓解因注意力分布不均导致的对象幻觉。

### 2.4 Look Twice Before You Answer

**策略**：记忆空间视觉回溯（Memory-Space Visual Retracing）。在生成答案前，显式回溯视觉信息，减少因记忆衰减引起的幻觉。

### 2.5 Latent Space Steering（ICLR 2025）

**策略**：通过激活空间干预（activation steering），在 inference 时将模型的隐表示推向更"忠实于视觉"的方向。

**效果**：无需 fine-tuning，直接在推理时干预，降低幻觉率。

**参考**：ziansu/awesome-llm-steering 收录。

---

## 三、VL-Reward Model（VL-GenRM）

### 3.1 当前设计

VL-GenRM 接收（问题、图像、模型输出）三元组，输出对输出质量的评分或偏好判断。

**两种形式**：
- **Scalar reward**：单一数值，用于 RL 更新
- **Natural language critique**（Critic-V）：自然语言反馈，更细粒度但更复杂

### 3.2 VL-RewardBench 的关键发现

1. **普遍性弱点**：无论开源还是闭源，所有 VL-GenRM 的精度都显著低于预期。
2. **相关性**：VL-RewardBench 分数与 MMMU-Pro（Best-of-N 采样）的 Pearson r > 0.9——reward model 质量直接决定 TTS 天花板。
3. **三个核心洞见**：
   - 视觉幻觉检测是最难的子任务
   - 复杂推理需要比简单 VQA 更强的 reward model
   - 数据集规模不能替代数据质量

### 3.3 改进方向

当前 VL-GenRM 研究的三条路线：

**路线 1：更好的训练数据**  
高质量的 chosen/rejected 对，覆盖更多视觉幻觉类型和推理错误模式。

**路线 2：过程奖励（PRM）**  
不仅评判最终答案，对推理链的每一步打分。VisualPRM（InternVL 团队）是当前最完整的视觉 PRM 实现。

**路线 3：分离感知奖励与推理奖励**（PEARL 思路）  
感知验证与推理验证解耦，分别建模，避免两者信号混淆。

---

## 四、空间推理幻觉（特殊类型）

MINDCUBE Benchmark 揭示的系统性问题：

**任务**：基于有限视角建立空间心理模型。
- 位置表征（cognitive mapping）
- 视角理解（perspective-taking）
- 动态仿真（mental simulation）

**结果**：当前 SOTA VLM 的表现仅略优于随机猜测。

**根本原因**：当前 VLM 擅长识别图像中的物体，但无法在脑中构建三维空间模型（缺乏空间想象力）。这不是幻觉的传统定义，而是一种更基础的认知缺失。

---

## 五、工业异常检测中的幻觉

MMAD（ICLR 2025）：多模态 LLM 工业异常检测综合 benchmark。

**挑战**：工业场景中的细微异常（划痕、形变、颜色偏差）需要高精度感知，VLM 幻觉在此代价极高。

**现状**：专用小模型（结合 OCR + 规则）在精度和可靠性上仍优于端到端大模型。

---

## 六、关键论文列表

| 论文 | Venue | 贡献 |
|---|---|---|
| RLHF-V | NeurIPS | 细粒度纠正性反馈 |
| OPERA | CVPR 2024 | 过信惩罚 + 回溯分配 |
| AGLA | - | 全局-局部注意力组合 |
| VL-RewardBench | CVPR 2025 | VL 奖励模型综合评测 |
| PEARL | arXiv:2511.18437 | 感知门控 RLVR |
| Reducing Hallucinations via Latent Steering | ICLR 2025 | 激活空间干预 |
| Critic-V | CVPR 2025 | 自然语言 critic 反馈 |
| MMAD | ICLR 2025 | 工业异常检测 benchmark |
| MINDCUBE | ICCV 2025 | 空间推理缺陷 benchmark |

---

*Sources: BradyFU/Awesome-Multimodal-Large-Language-Models, VL-RewardBench, arXiv:2511.18437*
