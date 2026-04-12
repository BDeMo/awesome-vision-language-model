# 视觉编码与 Token 压缩

> 覆盖视觉 token 数量、压缩策略、位置编码设计，及效率-性能 trade-off。

---

## 一、问题背景

VLM 的推理代价瓶颈：视觉 token 数量通常远超文本 token。

| 图像规模 | 典型 token 数量 |
|---|---|
| 224×224 | ~256 tokens |
| 448×448 | ~1024 tokens |
| 高分辨率（dynamic slice） | 2000–10000 tokens |
| 视频（64 帧） | 16000–65000 tokens |

LLM attention 的 O(n²) 复杂度使得长视觉序列代价极高，是效率优化的核心靶点。

---

## 二、视觉编码器设计

### 2.1 标准 ViT + 全局 Attention（InternViT）

InternVL 系列使用 InternViT-6B（448px）+ 标准 full attention。  
优点：特征质量高；缺点：高分辨率时 O(n²) 代价大。

### 2.2 Window Attention ViT（Qwen2.5-VL）

**设计**：大部分 ViT 层使用局部 window attention，少数层保留全局 attention。

```
局部窗口层：每个 patch 只与同一窗口内的 patch 交互 → O(n)
全局注意力层：保留跨区域感知能力（稀疏，少量层）
```

**效果**：计算复杂度从 O(n²) 降至近 O(n)，对长视频/高分辨率图像尤其关键。

### 2.3 V2PE（Variable Visual Position Encoding，InternVL3）

**问题**：传统 RoPE 对视觉 token 使用与文本相同的均匀 +1 位置增量，高分辨率图像会产生极大的位置 index，超出 LLM 有效处理范围。

**V2PE 设计**：对视觉 token 使用更小、灵活的位置增量（可配置）：

```
文本 token:   pos_i = pos_{i-1} + 1
视觉 token:   pos_i = pos_{i-1} + δ,  δ << 1（如 1/4 或 1/8）
```

**效果**：相同视觉内容占用更小的位置空间，允许在同一上下文窗口内处理更多图像。

### 2.4 2D-RoPE 与 MRoPE（Qwen2.5-VL）

**2D-RoPE**：在 ViT 中将位置编码扩展为二维（行、列），原生感知图像空间结构，替代一维展平后的位置编码。

**MRoPE**（Multimodal RoPE）：在视频时序维度添加独立的旋转位置编码，支持秒级时间戳定位。

---

## 三、视觉 Token 压缩策略

### 3.1 MLP Merger（Qwen2.5-VL 的做法）

**设计**：将空间相邻的 patch 分组（如 2×2），拼接后通过两层 MLP 投影到 LLM embedding 维度。

```
原始 patch: [p1, p2, p3, p4]  (2×2 邻域)
→ concat: [p1 ‖ p2 ‖ p3 ‖ p4]
→ MLP: → 1 个 token（压缩 4:1）
```

**特点**：保留空间关系（邻域内 patch 聚合），无信息损失（非选择性丢弃），计算轻量。

### 3.2 Visual Resolution Router（ViR，InternVL3.5）

**设计**：基于每个 patch 的语义复杂度（semantic richness）动态路由至不同压缩率。

```
高语义密度 patch（如文字、细节）→ 保留更多 token（256 tokens/patch group）
低语义密度 patch（如背景、天空）→ 大力压缩（64 tokens/patch group）
```

**实现**：轻量路由器模块（Router Network），输入 patch 特征，输出压缩率 choice。

**效果**：整体视觉 token 数减少最多 50%，性能几乎无损（通过 ViCO 对齐保证）。

**ViCO（Visual Consistency Learning）**：额外训练阶段，强制模型在不同压缩率下产生一致响应，使模型"知道"自己看到的是压缩版。

### 3.3 Dynamic-LLaVA（ICLR 2025）

**设计**：动态视觉-语言上下文稀疏化（Dynamic Vision-Language Context Sparsification）。

```
预测每个视觉 token 对当前问题的重要性分数
→ 低重要性 token 在 LLM 层间逐步丢弃
→ 计算量随问题难度和图像内容动态变化
```

**与 ViR 的区别**：ViR 在视觉编码阶段压缩；Dynamic-LLaVA 在 LLM 前向传播过程中动态稀疏化。

### 3.4 LaViT：动态视觉 Tokenization

**设计**：基于内容复杂度动态决定每张图像的 token 数量（selector + merger 模块）。

```
复杂区域（人脸、文字、边缘）→ 更多 token
简单区域（背景、纯色）→ 合并为少量 token
```

**特点**：token 数量自适应，而非固定压缩比。

---

## 四、KV Cache 压缩（推理阶段）

关键论文来自 xlite-dev/Awesome-LLM-Inference：

### 4.1 DynamicKV

任务感知的自适应 KV cache 压缩，根据任务类型（生成 vs 检索）调整压缩策略。

### 4.2 LOOK-M

Look-Once Optimization：专为多模态长上下文推理设计，对视觉 token 的 KV cache 做一次性优化后复用。

### 4.3 MInference（Microsoft）

动态稀疏注意力加速 pre-filling 阶段，对长上下文 LLM/VLM 效果显著（无需 fine-tuning）。

### 4.4 Inference-Time Hyper-Scaling（NVIDIA）

将 KV cache 压缩与 test-time scaling 结合：在有限内存下实现更大的 Best-of-N 采样规模。

---

## 五、DvD（Decoupled Vision-Language Deployment，InternVL3.5）

**设计**：ViT 和 LLM 分置于不同 GPU。

```
GPU-0: InternViT（视觉编码）
GPU-1..n: Qwen LLM（语言生成）

通信：编码完成的视觉 token 通过 GPU 间通信传至 LLM
好处：两者计算并行，GPU 利用率最大化
```

**与 ViR 组合**：DvD + ViR 实现 4.05× 推理加速（vs InternVL3）。

---

## 六、效率-性能 Trade-off 综合对比

| 方法 | 压缩时机 | 压缩率 | 自适应性 | 代表工作 |
|---|---|---|---|---|
| MLP Merger | 视觉编码后 | 固定 4:1 | 否 | Qwen2.5-VL |
| ViR | 视觉编码后 | 动态 4:1~16:1 | 是（按 patch） | InternVL3.5 |
| Dynamic-LLaVA | LLM 层间 | 动态 | 是（按问题） | ICLR 2025 |
| LaViT | 视觉 tokenization | 动态 | 是（按内容） | 独立工作 |
| KV Cache | 推理时 | 动态 | 是（按 layer） | MInference 等 |

---

## 七、开放问题

1. **感知质量与 token 数量的 Pareto 最优**：对于哪类任务，多少 token 是充分的？目前缺乏系统性研究。
2. **压缩对 OCR/细粒度文档理解的影响**：文字区域高度依赖 token 精度，过度压缩会严重损伤 OCR 性能。
3. **跨分辨率一致性**：ViCO 是当前解法，但其泛化性在 OOD 分辨率上有待验证。

---

*Sources: arXiv:2504.10479, arXiv:2508.18265, arXiv:2502.13923, xlite-dev/Awesome-LLM-Inference*
