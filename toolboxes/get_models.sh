#!/usr/bin/env bash
# /opt/get_models.sh — download GGUF models for llama.cpp (resume-friendly)
set -euo pipefail

MODEL_HOME="${MODEL_HOME:-/mnt/models}"
HF_BASE="https://huggingface.co"

download_if_missing () {
  local repo="$1"
  local remote="$2"
  local dest_dir="$3"

  local dest_file="$dest_dir/$(basename "$remote")"

  if [[ -f "$dest_file" ]]; then
    echo "✓ Already present: $dest_file"
    return
  fi

  local url="$HF_BASE/$repo/resolve/main/$remote"
  echo "↓ Downloading $(basename "$remote") → $dest_file"
  mkdir -p "$dest_dir"

  local curl_args=(-L -C - --progress-bar -o "$dest_file")
  [[ -n "${HF_TOKEN:-}" ]] && curl_args+=(-H "Authorization: Bearer $HF_TOKEN")
  curl "${curl_args[@]}" "$url"
}

usage() {
  cat <<USAGE
Usage: get_models.sh <model>

Models:
  qwen3-coder    Qwen3-Coder-Next UD-Q8_K_XL (~86 GB, 3 shards)
  glm-flash      GLM-4.7-Flash BF16 (~19 GB, 2 shards)
  gpt-oss-q4     GPT-oss 120B UD-Q4_K_XL (~55 GB, 2 shards)
  gpt-oss-q6     GPT-oss 120B UD-Q6_K_XL (~75 GB, 2 shards)
  qwen35-27b     Qwen3.5-27B BF16 (~54 GB, 2 shards)
  qwen35-122b    Qwen3.5-122B-A10B UD-Q4_K_XL (~55 GB, 3 shards)

Downloads to: $MODEL_HOME/<model-dir>/
Override with: MODEL_HOME=/path/to/models get_models.sh <model>

Notes:
- Downloads RESUME automatically (curl -C -).
- Set HF_TOKEN for gated models.
- llama-server reads the first shard and finds the rest.
USAGE
}

case "${1:-}" in
  qwen3-coder)
    DEST="$MODEL_HOME/Qwen3-Coder-Next-UD-Q8_K_XL"
    echo "==> Qwen3-Coder-Next UD-Q8_K_XL (~86 GB)"
    download_if_missing "unsloth/Qwen3-Coder-Next-GGUF" "UD-Q8_K_XL/Qwen3-Coder-Next-UD-Q8_K_XL-00001-of-00003.gguf" "$DEST"
    download_if_missing "unsloth/Qwen3-Coder-Next-GGUF" "UD-Q8_K_XL/Qwen3-Coder-Next-UD-Q8_K_XL-00002-of-00003.gguf" "$DEST"
    download_if_missing "unsloth/Qwen3-Coder-Next-GGUF" "UD-Q8_K_XL/Qwen3-Coder-Next-UD-Q8_K_XL-00003-of-00003.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/Qwen3-Coder-Next-UD-Q8_K_XL-00001-of-00003.gguf"
    ;;
  glm-flash)
    DEST="$MODEL_HOME/GLM-4.7-Flash-BF16"
    echo "==> GLM-4.7-Flash BF16 (~19 GB)"
    download_if_missing "unsloth/GLM-4.7-Flash-GGUF" "BF16/GLM-4.7-Flash-BF16-00001-of-00002.gguf" "$DEST"
    download_if_missing "unsloth/GLM-4.7-Flash-GGUF" "BF16/GLM-4.7-Flash-BF16-00002-of-00002.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/GLM-4.7-Flash-BF16-00001-of-00002.gguf"
    ;;
  gpt-oss-q4)
    DEST="$MODEL_HOME/gpt-oss-120b-UD-Q4_K_XL"
    echo "==> GPT-oss 120B UD-Q4_K_XL (~55 GB)"
    download_if_missing "unsloth/GPT-oss-120B-GGUF" "UD-Q4_K_XL/gpt-oss-120b-UD-Q4_K_XL-00001-of-00002.gguf" "$DEST"
    download_if_missing "unsloth/GPT-oss-120B-GGUF" "UD-Q4_K_XL/gpt-oss-120b-UD-Q4_K_XL-00002-of-00002.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/gpt-oss-120b-UD-Q4_K_XL-00001-of-00002.gguf"
    ;;
  gpt-oss-q6)
    DEST="$MODEL_HOME/gpt-oss-120b-UD-Q6_K_XL"
    echo "==> GPT-oss 120B UD-Q6_K_XL (~75 GB)"
    download_if_missing "unsloth/GPT-oss-120B-GGUF" "UD-Q6_K_XL/gpt-oss-120b-UD-Q6_K_XL-00001-of-00002.gguf" "$DEST"
    download_if_missing "unsloth/GPT-oss-120B-GGUF" "UD-Q6_K_XL/gpt-oss-120b-UD-Q6_K_XL-00002-of-00002.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/gpt-oss-120b-UD-Q6_K_XL-00001-of-00002.gguf"
    ;;
  qwen35-27b)
    DEST="$MODEL_HOME/Qwen3.5-27B-BF16"
    echo "==> Qwen3.5-27B BF16 (~54 GB)"
    download_if_missing "unsloth/Qwen3.5-27B-GGUF" "BF16/Qwen3.5-27B-BF16-00001-of-00002.gguf" "$DEST"
    download_if_missing "unsloth/Qwen3.5-27B-GGUF" "BF16/Qwen3.5-27B-BF16-00002-of-00002.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/Qwen3.5-27B-BF16-00001-of-00002.gguf"
    ;;
  qwen35-122b)
    DEST="$MODEL_HOME/Qwen3.5-122B-A10B-UD-Q4_K_XL"
    echo "==> Qwen3.5-122B-A10B UD-Q4_K_XL (~55 GB)"
    download_if_missing "unsloth/Qwen3.5-122B-A10B-GGUF" "UD-Q4_K_XL/Qwen3.5-122B-A10B-UD-Q4_K_XL-00001-of-00003.gguf" "$DEST"
    download_if_missing "unsloth/Qwen3.5-122B-A10B-GGUF" "UD-Q4_K_XL/Qwen3.5-122B-A10B-UD-Q4_K_XL-00002-of-00003.gguf" "$DEST"
    download_if_missing "unsloth/Qwen3.5-122B-A10B-GGUF" "UD-Q4_K_XL/Qwen3.5-122B-A10B-UD-Q4_K_XL-00003-of-00003.gguf" "$DEST"
    echo ""
    echo "Run with: llama-server --no-mmap -fa 1 -m $DEST/Qwen3.5-122B-A10B-UD-Q4_K_XL-00001-of-00003.gguf"
    ;;
  ""|-h|--help|help)
    usage
    ;;
  *)
    echo "Unknown model: $1" >&2
    usage
    exit 1
    ;;
esac

echo "✓ Done."
