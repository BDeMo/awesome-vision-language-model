#!/bin/bash
# fetch_paper.sh — 快速从 arXiv 抓取论文摘要并生成阅读笔记框架
# 用法: ./fetch_paper.sh 2504.10479
# 依赖: curl
# 注意: 请在本地机器上运行（需要访问 export.arxiv.org）

set -e

if [ -z "$1" ]; then
    echo "用法: $0 <arXiv ID>"
    echo "示例: $0 2504.10479"
    exit 1
fi

ARXIV_ID="$1"
API_URL="https://export.arxiv.org/abs/${ARXIV_ID}"
API_JSON="https://export.arxiv.org/api/query?id_list=${ARXIV_ID}"

echo "正在获取 arXiv:${ARXIV_ID} ..."

# 使用 arXiv API 获取 XML 数据
RESPONSE=$(curl -s "${API_JSON}")

# 解析标题
TITLE=$(echo "$RESPONSE" | grep -oP '(?<=<title>)[^<]+' | tail -1 | tr -d '\n' | sed 's/^[[:space:]]*//')

# 解析作者（取前3位）
AUTHORS=$(echo "$RESPONSE" | grep -oP '(?<=<name>)[^<]+' | head -3 | paste -sd ', ')

# 解析摘要（截取前500字符）
ABSTRACT=$(echo "$RESPONSE" | grep -oP '(?<=<summary>)[^<]+' | head -1 | tr -d '\n' | sed 's/^[[:space:]]*//' | cut -c1-600)

# 解析日期
DATE=$(echo "$RESPONSE" | grep -oP '(?<=<published>)[^<]+' | head -1 | cut -c1-10)

if [ -z "$TITLE" ]; then
    echo "❌ 无法获取论文信息，请检查 arXiv ID 是否正确"
    exit 1
fi

# 生成文件名（截取标题前40字符）
SHORT_TITLE=$(echo "$TITLE" | sed 's/[^a-zA-Z0-9 ]//g' | tr ' ' '_' | cut -c1-40)
FILENAME="${DATE:0:7}_${SHORT_TITLE}.md"
OUTPUT_PATH="$(dirname "$0")/../reading_notes/${FILENAME}"

echo "📄 标题: ${TITLE}"
echo "👥 作者: ${AUTHORS} et al."
echo "📅 日期: ${DATE}"
echo ""

# 生成笔记文件
cat > "$OUTPUT_PATH" << EOF
# ${TITLE}

## 基本信息

| 字段 | 内容 |
|---|---|
| **标题** | ${TITLE} |
| **arXiv** | arXiv:${ARXIV_ID} |
| **Venue** | TODO |
| **作者** | ${AUTHORS} et al. |
| **日期** | ${DATE} |
| **主题标签** | \`#TODO\` |
| **相关性** | 高 / 中 / 低 |

---

## 一句话总结

> TODO

---

## 摘要（自动抓取）

${ABSTRACT}...

[原文链接](https://arxiv.org/abs/${ARXIV_ID})

---

## 动机（Problem）

> TODO

---

## 方法（Method）

> TODO

---

## 实验（Experiments）

| Benchmark | 本文 | Baseline | Δ |
|---|---|---|---|
| TODO | | | |

---

## 强项 / 弱项

**强项**：
1. 

**弱项**：
1. 

---

## 对我的研究启示

> TODO

---

*阅读日期：$(date +%Y-%m-%d)*
EOF

echo "✅ 笔记已生成：reading_notes/${FILENAME}"
