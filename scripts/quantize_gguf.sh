#!/usr/bin/env bash
set -Eeuo pipefail

# Build all six planned GGUF variants from a FINAL, MERGED Hugging Face
# checkpoint. This script intentionally refuses to run on an empty checkpoint.
#
# Usage:
#   ./scripts/quantize_gguf.sh /path/to/merged-checkpoint [output-dir]
#
# Environment:
#   LLAMA_CPP_DIR   llama.cpp checkout containing convert_hf_to_gguf.py
#   LLAMA_QUANTIZE  path to llama-quantize (default: llama-quantize on PATH)
#   PYTHON          Python executable (default: python3)

MODEL_DIR="${1:-}"
OUT_DIR="${2:-./dist/gguf}"
PYTHON="${PYTHON:-python3}"
LLAMA_QUANTIZE="${LLAMA_QUANTIZE:-llama-quantize}"
LLAMA_CPP_DIR="${LLAMA_CPP_DIR:-}"

if [[ -z "$MODEL_DIR" || ! -d "$MODEL_DIR" ]]; then
  echo "Usage: $0 /path/to/merged-checkpoint [output-dir]" >&2
  exit 2
fi

if [[ -z "$LLAMA_CPP_DIR" ]]; then
  echo "Set LLAMA_CPP_DIR to your llama.cpp checkout." >&2
  exit 2
fi

CONVERTER="$LLAMA_CPP_DIR/convert_hf_to_gguf.py"
if [[ ! -f "$CONVERTER" ]]; then
  echo "Missing converter: $CONVERTER" >&2
  exit 2
fi

if ! command -v "$PYTHON" >/dev/null 2>&1; then
  echo "Python executable not found: $PYTHON" >&2
  exit 2
fi
if ! command -v "$LLAMA_QUANTIZE" >/dev/null 2>&1; then
  echo "llama-quantize not found: $LLAMA_QUANTIZE" >&2
  exit 2
fi

# Require the basic HF checkpoint files. Model architecture support still
# depends on the installed converter version.
for required in config.json; do
  if [[ ! -f "$MODEL_DIR/$required" ]]; then
    echo "Missing required checkpoint file: $MODEL_DIR/$required" >&2
    exit 2
  fi
done
if ! compgen -G "$MODEL_DIR/*.safetensors" >/dev/null && [[ ! -f "$MODEL_DIR/pytorch_model.bin" ]]; then
  echo "No safetensors shard or pytorch_model.bin found in $MODEL_DIR" >&2
  exit 2
fi

mkdir -p "$OUT_DIR"
F16="$OUT_DIR/PebbleCode-1.5B-F16.gguf"

echo "==> Converting merged checkpoint to F16 GGUF"
"$PYTHON" "$CONVERTER" "$MODEL_DIR" --outfile "$F16" --outtype f16

if [[ ! -s "$F16" ]]; then
  echo "F16 conversion did not produce a non-empty file." >&2
  exit 1
fi

quantize_one() {
  local kind="$1"
  local file="$OUT_DIR/PebbleCode-1.5B-${kind}.gguf"
  echo "==> Quantizing $kind"
  "$LLAMA_QUANTIZE" "$F16" "$file" "$kind"
  if [[ ! -s "$file" ]]; then
    echo "Quantization $kind did not produce a non-empty file." >&2
    exit 1
  fi
}

for kind in Q2_K Q3_K_M Q4_K_M Q5_K_M Q6_K Q8_0; do
  quantize_one "$kind"
done

echo "==> Writing artifact checksums and sizes"
(
  cd "$OUT_DIR"
  sha256sum PebbleCode-1.5B-Q2_K.gguf \
    PebbleCode-1.5B-Q3_K_M.gguf \
    PebbleCode-1.5B-Q4_K_M.gguf \
    PebbleCode-1.5B-Q5_K_M.gguf \
    PebbleCode-1.5B-Q6_K.gguf \
    PebbleCode-1.5B-Q8_0.gguf > SHA256SUMS
  stat -c '%n %s bytes' PebbleCode-1.5B-Q2_K.gguf \
    PebbleCode-1.5B-Q3_K_M.gguf \
    PebbleCode-1.5B-Q4_K_M.gguf \
    PebbleCode-1.5B-Q5_K_M.gguf \
    PebbleCode-1.5B-Q6_K.gguf \
    PebbleCode-1.5B-Q8_0.gguf > FILESIZES.txt
)

echo "Done. Artifacts are in: $OUT_DIR"
echo "IMPORTANT: run GGUF/runtime smoke tests before uploading."
