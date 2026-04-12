# 统一理解-生成模型（Unified Multimodal Models）

> 将多模态理解（VQA、captioning、推理）与图像/视频生成在单一框架内统一的模型方向。

---

## 一、为什么需要统一？

传统分工：
- **理解模型**（LLaVA、InternVL、Qwen-VL）：擅长语义理解、推理、QA
- **生成模型**（DALL-E、SD、FLUX）：擅长高质量图像合成

独立演化的代价：参数重复、跨模态组合能力受限、无法在统一上下文中交错生成与理解。

统一模型的潜在优势：
1. 统一 in-context learning（看图、理解、再生成，在一个对话流中）
2. 参数共享，降低部署成本
3. 涌现新能力（如：推理后生成可视化答案）

---

## 二、核心架构矛盾：理解 vs 生成的编码需求

**Janus（CVPR 2025）** 是第一个系统性指出这一矛盾的工作：

| 任务 | 信息需求 | 合适的编码器 |
|---|---|---|
| 多模态理解 | 高维语义特征 | SigLIP（连续语义编码） |
| 视觉生成 | 低级像素离散 token | VQ tokenizer |

**前人错误**：Chameleon 等用单一编码器同时承担两个角色，产生冲突。

---

## 三、主流架构分类

根据 AIDC-AI survey（arXiv:2505.02567），统一模型分三类：

### 类型 1：纯自回归（MLLM-AR）

所有模态（文本、图像、视频、音频）均转为离散 token，用 AR transformer 统一处理。

**代表作**：
- **Emu3**（BAAI，2024）：纯 next-token prediction，"Emu3: Next-Token Prediction is All You Need"
- **Emu3.5**（arXiv:2510.26583，2025）：扩展为 world learner，增强视频和 3D 理解

**优点**：架构简洁，可直接复用 LLM scaling 经验  
**缺点**：图像离散化会损失细节；生成质量难以匹敌专用扩散模型

### 类型 2：AR + 扩散混合（MLLM-AR + Diffusion）

用 AR 模型处理理解/规划，扩散模型负责高保真生成。

**代表作**：
- **Show-o / Show-o2**（NUS ShowLab，2025）：AR 处理文本 token，扩散处理图像 token，在同一 transformer 内统一调度
- **BAGEL**（2025）：GPT-4o 级别统一模型
- **BLIP3-o**（May 2025）：Flow matching over CLIP features（语义空间而非像素空间），提升生成多样性和 prompt 对齐

**优点**：生成质量高；理解能力借助 LLM  
**缺点**：两个生成头复杂度高；训练目标协调难

### 类型 3：隐空间对齐框架

将不同模态显式投影到共享隐空间，用对齐模块做跨模态检索与翻译。

**代表作**：
- **OmniBridge**（Sep 2025）：双向对齐模块，用于高效跨模态检索

---

## 四、Janus 系列（DeepSeek）详解

### Janus（CVPR 2025，arXiv:2410.13848）

**核心设计**：解耦视觉编码路径，共享 AR transformer 主干。

```
理解路径：Image → SigLIP encoder → Understanding Adaptor → LLM
生成路径：Image → VQ tokenizer → Generation Adaptor → LLM
文本路径：Text → LLM tokenizer → LLM
                                    ↓
                          Unified AR Transformer
                                    ↓
                      理解输出（LLM head）/ 生成输出（Image head）
```

**三阶段训练**：
1. Stage I：训练 adaptor 和 image head（LLM 冻结）
2. Stage II：联合预训练（解冻 LLM，保留两个编码器冻结）
3. Stage III：SFT（解冻理解编码器）

### Janus-Pro（arXiv:2501.17811，2025.01）

对 Janus 的改进：
1. 优化训练策略（Stage II 的 ImageNet 预热阶段重新设计）
2. 扩大训练数据规模
3. 更大模型（7B）

**效果**：理解和文生图指令跟随同步提升，生成稳定性增强。

### JanusFlow（2024.11）

将自回归与 **rectified flow**（流匹配）结合的最简架构。  
Flow matching 的生成质量接近扩散模型，但更简洁，训练更稳定。

---

## 五、统一 Token 化：核心技术挑战

视觉 tokenization 的设计空间：

| 策略 | 代表 | 理解能力 | 生成质量 |
|---|---|---|---|
| 像素级 VQ | Emu3、Janus 生成路径 | 中 | 中 |
| 语义级（CLIP/SigLIP） | Janus 理解路径 | 强 | 弱（无像素细节） |
| 双路（semantic + pixel） | ILLUME+、Janus | 强 | 强 |
| Flow matching on CLIP | BLIP3-o | 强 | 强（语义对齐生成） |
| 动态 tokenization | LaViT | 强 | 强（自适应 token 数量） |

**2025年共识**：单一编码器无法同时满足理解与生成，双路或混合方案是当前最优解。

---

## 六、前沿进展（2025 下半年—2026）

| 论文 | 时间 | 贡献 |
|---|---|---|
| OmniGen2 | Jun 2025 | 高级多模态生成探索 |
| UniFork | Jun 2025 | 浅层共享 + 深层分离的 Y 形架构 |
| Show-o2 | Jun 2025 | 改进原生统一模型 |
| MindOmni | May 2025 | RGPO：将推理引入生成（Reasoning Generation Policy Optimization） |
| Selftok | May 2025 | 自回归生成的离散视觉 token，兼顾扩散推理 |
| BLIP3-o | May 2025 | Flow matching over semantic CLIP space |
| Reconstruction Alignment | Sep 2025 | 重建对齐提升统一模型 |
| Uni-CoT | Oct 2025 | 跨文本与视觉的统一 CoT 推理 |

---

## 七、开放问题

1. **质量 vs 统一性的 trade-off**：统一模型的生成质量仍普遍低于专用扩散模型（SD 3、FLUX）。
2. **理解-生成干扰**：联合训练中两个任务会相互干扰，如何在共享参数下最小化负迁移？
3. **统一 CoT**：能否让模型在推理链中内嵌视觉生成（"画出中间步骤"），目前仍是开放问题。

---

## 八、关键引用

```bibtex
@inproceedings{wu2025janus,
  title={Janus: Decoupling Visual Encoding for Unified Multimodal Understanding and Generation},
  author={Wu, Chengyue and Chen, Xiaokang and ...},
  booktitle={CVPR},
  year={2025}
}

@article{chen2025januspro,
  title={Janus-Pro: Unified Multimodal Understanding and Generation with Data and Model Scaling},
  author={Chen, Xiaokang and Wu, Zhiyu and ...},
  journal={arXiv preprint arXiv:2501.17811},
  year={2025}
}

@article{zhang2025unified_survey,
  title={Unified Multimodal Understanding and Generation Models: Advances, Challenges, and Opportunities},
  author={Zhang, Xinjie and Guo, Jintao and ...},
  journal={arXiv preprint arXiv:2505.02567},
  year={2025}
}
```

---

*Sources: arXiv:2410.13848, arXiv:2501.17811, arXiv:2505.02567, showlab/Awesome-Unified-Multimodal-Models*
