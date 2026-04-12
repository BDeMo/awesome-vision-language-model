#!/bin/bash
# fetch_paper.sh — Quickly fetch an arXiv paper abstract and generate a reading note skeleton
# Usage: ./fetch_paper.sh 2504.10479
# Dependencies: curl
# Note: Run locally (requires access to export.arxiv.org)

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <arXiv ID>"
    echo "Example: $0 2504.10479"
    exit 1
fi

ARXIV_ID="$1"
API_URL="https://export.arxiv.org/abs/${ARXIV_ID}"
API_JSON="https://export.arxiv.org/api/query?id_list=${ARXIV_ID}"

echo "Fetching arXiv:${ARXIV_ID} ..."

# Fetch XML data via arXiv API
RESPONSE=$(curl -s "${API_JSON}")

# Parse title
TITLE=$(echo "$RESPONSE" | grep -oP '(?<=<title>)[^<]+' | tail -1 | tr -d '\n' | sed 's/^[[:space:]]*//')

# Parse authors (first 3)
AUTHORS=$(echo "$RESPONSE" | grep -oP '(?<=<name>)[^<]+' | head -3 | paste -sd ', ')

# Parse abstract (first 600 chars)
ABSTRACT=$(echo "$RESPONSE" | grep -oP '(?<=<summary>)[^<]+' | head -1 | tr -d '\n' | sed 's/^[[:space:]]*//' | cut -c1-600)

# Parse date
DATE=$(echo "$RESPONSE" | grep -oP '(?<=<published>)[^<]+' | head -1 | cut -c1-10)

if [ -z "$TITLE" ]; then
    echo "Error: Could not fetch paper info. Please check the arXiv ID."
    exit 1
fi

# Generate filename (first 40 chars of title)
SHORT_TITLE=$(echo "$TITLE" | sed 's/[^a-zA-Z0-9 ]//g' | tr ' ' '_' | cut -c1-40)
FILENAME="${DATE:0:7}_${SHORT_TITLE}.md"
OUTPUT_PATH="$(dirname "$0")/../reading_notes/${FILENAME}"

echo "Title: ${TITLE}"
echo "Authors: ${AUTHORS} et al."
echo "Date: ${DATE}"
echo ""

# Generate note file
cat > "$OUTPUT_PATH" << EOF
# ${TITLE}

## Basic Information

| Field | Content |
|---|---|
| **Title** | ${TITLE} |
| **arXiv** | arXiv:${ARXIV_ID} |
| **Venue** | TODO |
| **Authors** | ${AUTHORS} et al. |
| **Date** | ${DATE} |
| **Tags** | \`#TODO\` |
| **Relevance** | High / Medium / Low |

---

## One-Sentence Summary

> TODO

---

## Abstract (auto-fetched)

${ABSTRACT}...

[Full paper](https://arxiv.org/abs/${ARXIV_ID})

---

## Motivation (Problem)

> TODO

---

## Method

> TODO

---

## Experiments

| Benchmark | This Paper | Baseline | Delta |
|---|---|---|---|
| TODO | | | |

---

## Strengths / Weaknesses

**Strengths**:
1.

**Weaknesses**:
1.

---

## Implications for My Research

> TODO

---

*Date read: $(date +%Y-%m-%d)*
EOF

echo "Note generated: reading_notes/${FILENAME}"
