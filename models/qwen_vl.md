# Qwen-VL 系列深度分析

> 覆盖 Qwen2.5-VL（arXiv:2502.13923）及 Qwen3-VL（arXiv:2511.21631）。  
> 最广泛被用作下游研究基础模型的开源 VLM 系列。

---

## 一、Qwen2.5-VL

### 架构总览

```
Image/Video → [Native Dynamic-Resolution ViT] → [MLP Merger] → Qwen2.5 LLM → Output
                   ↑                                  ↑
            Window Attention                  空间相邻 patch 分组压缩
            + 2D-RoPE
            + MRoPE（视频时间维度）
```

### 核心架构创新

#### 1. Native Dynamic-Resolution ViT（从零训练）

**与 InternVL 的关键区别**：InternVL 使用预训练 InternViT；Qwen2.5-VL 的 ViT 从零训练，专为动态分辨率设计。

**设计细节**：
- 图像 resize 为 28 的倍数，stride=14 生成 patches
- 支持任意宽高比，无需归一化或 padding
- 视频支持动态 FPS 采样（dynamic FPS sampling），将动态分辨率扩展至时序维度

#### 2. Window Attention（效率核心）

| 注意力类型 | 复杂度 | Qwen2.5-VL |
|---|---|---|
| Full Attention（Qwen2-VL） | O(n²) | ✗ |
| Window + Full 混合 | O(n) | ✓ |

**实现**：大部分层使用局部 window attention；少数层仍使用全局 full attention 保持跨区域感知。计算代价从二次降为线性，对高分辨率图像和长视频尤其关键。

#### 3. 2D-RoPE 与 MRoPE（Multimodal RoPE）

- **2D-RoPE**：在 ViT 中为视觉 patch 赋予二维位置编码，原生感知图像空间结构
- **MRoPE**：为视频帧添加时间维度的旋转位置编码，支持小时级视频的秒级事件定位，无需传统时间归一化

#### 4. MLP-based Vision-Language Merger

**问题**：ViT 产生的 patch 序列极长，直接输入 LLM 代价过高。

**设计**：将空间相邻的 patch 分组，拼接后通过两层 MLP 投影到 LLM embedding 维度。这是一种无损的局部压缩（保留空间关系），比 Q-Former 等方案更简单有效。

### 能力特性

| 能力 | 实现机制 |
|---|---|
| 高分辨率图像理解 | Native dynamic-resolution ViT |
| 小时级视频理解 | Dynamic FPS + MRoPE |
| 文档/表格/图表理解 | 细粒度感知预训练 |
| 电脑操控（GUI Agent） | 坐标理解 + 精细视觉定位 |
| 数学推理 | Qwen2.5 LLM 底座 |

### 规模配置

| 规模 | 参数量 | 定位 |
|---|---|---|
| Qwen2.5-VL-3B | 3B | 边缘部署 / 资源受限场景 |
| Qwen2.5-VL-7B | 7B | 研究常用基线 |
| Qwen2.5-VL-32B | 32B | 强力开源模型 |
| Qwen2.5-VL-72B | 72B | 旗舰，MMMU 70.2 |

### 性能

| Benchmark | Qwen2.5-VL-72B | 说明 |
|---|---|---|
| MMMU | 70.2 | 开源中游 |
| MathVista | 74.8 | 强数学推理 |
| MMStar | 70.8 | 综合感知 |

### 为什么 Qwen2.5-VL 成为"基础模型"

大量后续工作以 Qwen2.5-VL 为骨干的原因：
1. 全系列权重开源，Apache 2.0
2. Qwen2.5 LLM 底座语言能力强，RLVR 易于在其上收敛
3. 动态分辨率原生支持，适合需要高分辨率输入的下游任务
4. 3B/7B 小模型性能超越同规模竞品，适合资源受限研究

---

## 二、Qwen3-VL

**发布**：arXiv:2511.21631，2025年11月

### 相对 Qwen2.5-VL 的提升

- 更强的推理能力（基于 Qwen3 LLM 底座，36T tokens 预训练）
- Hybrid thinking mode：`/think`（长推理链）与 `/no_think`（直接回答）可切换
- 支持 119 种语言
- 生成能力增强

**注意**：Qwen3-VL 的完整技术报告细节在 arXiv:2511.21631，需进一步阅读。

---

## 三、关键引用

```bibtex
@article{bai2025qwen2vl,
  title={Qwen2.5-VL Technical Report},
  author={Qwen Team},
  journal={arXiv preprint arXiv:2502.13923},
  year={2025}
}

@article{qwen3vl2025,
  title={Qwen3-VL Technical Report},
  author={Qwen Team},
  journal={arXiv preprint arXiv:2511.21631},
  year={2025}
}
```

---

## 四、与 InternVL3 的架构对比

| 维度 | Qwen2.5-VL | InternVL3 |
|---|---|---|
| ViT 来源 | 从零训练 | InternViT 预训练 |
| 注意力策略 | Window + Full 混合 | 标准 Full Attention |
| 位置编码 | 2D-RoPE + MRoPE | V2PE（小增量） |
| 视觉压缩 | MLP merger（局部分组） | MLP projector |
| 视频支持 | 原生（Dynamic FPS） | 支持但非核心设计 |
| 预训练范式 | 两阶段（先文本 LLM） | Native multimodal |
| 语言底座 | Qwen2.5 | Qwen2.5 |

**结论**：两者语言底座相同，视觉编码策略是核心差异。Qwen2.5-VL 在效率设计（Window Attention）和时序理解上更完整；InternVL3 在预训练范式上更激进，语言能力保留更好。

---

*Sources: arXiv:2502.13923, arXiv:2511.21631, debuggercafe.com/qwen2-5-vl*
