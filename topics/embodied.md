# Embodied VLM / VLA

> 覆盖 Vision-Language-Action 模型、具身推理、机器人操控和导航。  
> 基于 jonyzhang2023/awesome-embodied-vla-va-vln。

---

## 一、VLM → VLA 的迁移瓶颈

**核心发现**（VLM4VLA，arXiv:2601.03309，ICLR 2026）：

> 视觉模块（而非语言模块）是 VLM 迁移到 VLA 的主要性能瓶颈。

**具体结论**：
1. VLM 初始化对 VLA 有一致的提升，但 VLM 的视觉能力≠具身控制能力
2. 提升 VLM 在具身特定技能上的表现（embodied QA、visual pointing、depth estimation），**不保证**下游控制性能改善
3. 向视觉编码器注入控制相关的监督信号，即使编码器在 fine-tuning 时被冻结，也能带来稳定增益

**含义**：VLM 预训练目标（语义理解）与具身控制需求（低延迟精确定位、连续动作预测）存在显著的 domain gap。

---

## 二、VLA 架构演化

### 2.1 早期范式

```
Perception → Planning → Control（三阶段分离）
优点：可解释；缺点：模态对齐弱，误差累积
```

### 2.2 LLM-as-semantic-intermediary

VLM 作为语义中介：理解指令 → 生成高层语义动作描述 → 底层控制器执行。

### 2.3 端到端 VLA（当前主流）

```
VLM backbone（理解视觉 + 语言指令）
    ↓ 直接生成 Action Tokens
Robot actuator
```

**优点**：端到端对齐，减少信息损失  
**挑战**：动作 token 的表示方式（连续 vs 离散）、数据集规模

### 2.4 混合架构（最新趋势）

**HybridVLA（7B）**：扩散头（smooth 连续轨迹）+ AR 头（推理链）在统一框架内。

**Fast-in-Slow**（Kahneman 双系统理论）：
```
慢系统（VLM backbone）：高层推理，认知丰富
快系统（低延迟执行模块）：实时响应
```

**RationalVLA**：通过可学习隐 embedding 将 VL 推理与低层操控策略连接，过滤不可行指令。

---

## 三、2025–2026 关键模型

| 模型 | 机构 | 贡献 |
|---|---|---|
| OmniVLA | Microsoft Research | 多传感器融合 VLA（RGB + Depth + Force） |
| π0.6 | Physical Intelligence | 从真实经验中持续学习 |
| VLA-0 | NVIDIA | Zero modification，直接将 VLM 转为 SOTA VLA |
| GraspVLA | CoRL 2025 | 10亿合成动作数据预训练的抓取基础模型 |
| GR-3 | ByteDance Seed | 通用灵巧操控 |
| UniVLA | - | 统一视觉-语言-动作框架 |
| Vlaser | ICLR 2026 | 基于 InternVL3 SFT，专注具身推理 |

---

## 四、强化学习在 VLA 中的应用

**RL + VLA 的优势**：
- 可以从交互中学习（无需大量演示数据）
- 适应新任务和新环境
- 整合人类反馈（RLHF 思路迁移至机器人）

**当前挑战**：
- 真实机器人交互数据稀缺且昂贵
- Reward function 设计困难（稀疏奖励）
- 安全性约束（现实世界的探索代价高）

**Cosmos-Reason1-7B**（NVIDIA）：将具身推理专门化的 7B VLM。

---

## 五、视觉导航（VLN）

| 方向 | 代表工作 |
|---|---|
| 语义地图导航 | Multimodal Spatial Language Maps for Robot Navigation |
| 腿足机器人 | NaVILA（RSS 2025）：腿足机器人视觉-语言-动作模型 |
| 实时导航 | VL-Nav：实时视觉-语言导航与空间推理 |
| 无训练检索 | TRAVEL：Training-Free Retrieval and Alignment for VLN |
| 无人机 | OpenFly：大规模空中 VLN benchmark |
| Sim-to-Real | VR-Robo：Real→Sim→Real 框架，视觉机器人导航 |

---

## 六、具身场景中的数据挑战

**合成数据的潜力**：
- GraspVLA 使用 10亿合成动作数据预训练，证明合成数据在机器人任务上可行
- 但 sim-to-real gap 仍然显著

**具身推理数据集（Vlaser 的做法）**：
- Out-of-domain（OOD）具身推理数据
- 空间理解数据
- 视觉 Grounding 数据
- 具身 QA 数据

不同类型的数据组合产生不同的迁移效果，grounding 数据对控制性能的正迁移最强。

---

## 七、未解问题

1. **视觉编码器预训练目标**：当前 VLM 视觉预训练（contrastive, caption）与具身控制（精确空间位置、深度、接触点）需求不匹配。是否需要专门的具身视觉预训练目标？

2. **连续动作的表示**：AR 模型的离散 token 难以表示平滑连续动作，扩散头（HybridVLA）是当前解法，但增加了架构复杂度。

3. **长时域规划与短时域执行**：高层 CoT 规划（需要推理时间）与实时动作执行（需要低延迟）的矛盾，Fast-in-Slow 是一个工程解法，但理论上尚不清晰。

---

*Sources: arXiv:2601.03309, jonyzhang2023/awesome-embodied-vla-va-vln, ICCV 2025 VLA survey*
