# Quantization workflow

Run `scripts/quantize_gguf.sh` only against the final **merged PebbleCode checkpoint**, never the original unmodified base model or an unmerged adapter directory.

## Prerequisites

- A complete Hugging Face-style checkpoint directory containing `config.json` and model weights.
- A llama.cpp checkout with `convert_hf_to_gguf.py`.
- A built `llama-quantize` executable.
- Enough disk space for the F16 intermediate plus all six outputs.

## Example

```bash
export LLAMA_CPP_DIR="$HOME/src/llama.cpp"
export LLAMA_QUANTIZE="$LLAMA_CPP_DIR/build/bin/llama-quantize"

./scripts/quantize_gguf.sh ./outputs/merged-checkpoint ./dist/gguf
```

The converter's support for the selected model architecture must be checked against the exact llama.cpp revision in use. If conversion fails, stop and investigate; do not rename another model's GGUF as PebbleCode.

## After conversion

1. Inspect GGUF metadata and tensor counts with the tooling from the same llama.cpp checkout.
2. Load each file in a compatible runtime and run the same coding smoke tests.
3. Record the llama.cpp commit/version, source checkpoint revision, exact file sizes, and SHA-256 hashes.
4. Update `quantization/manifest.json` with measured values.
5. Upload the six validated GGUF files and manifest to [the GGUF Hugging Face repository](https://huggingface.co/okyanus-11/PebbleCode-1.5B-GGUF).

The script creates checksums and size records but does not claim the files are validated. Runtime testing is a separate release gate.
