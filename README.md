# PebbleCode

**Small model. Serious code.**

PebbleCode is an Okyanus-11 research project targeting an approximately 1.5B-parameter, balanced coding assistant for everyday developer workflows.

## Current status

**Research and development.** The base model is still being evaluated. No PebbleCode fine-tuned weights, benchmark results, or GGUF files are being claimed or released yet.

## Goals

- Code generation and completion
- Debugging and error explanation
- Code review and refactoring
- Unit-test generation
- Code explanation and documentation
- Practical support for Python, C++, JavaScript, Java, C, Rust, and SQL

## Planned development stages

1. Evaluate suitable base models and verify their licenses.
2. Build a licensed, deduplicated, quality-filtered coding dataset.
3. Establish reproducible base-model evaluations.
4. Run parameter-efficient supervised fine-tuning experiments.
5. Compare the fine-tuned checkpoint against the original base.
6. Merge and validate the final checkpoint.
7. Export and test six GGUF quantizations.
8. Publish model weights, cards, evaluation results, and checksums.

## Planned GGUF variants

The companion Hugging Face repository is [okyanus-11/PebbleCode-1.5B-GGUF](https://huggingface.co/okyanus-11/PebbleCode-1.5B-GGUF).

- Q2_K
- Q3_K_M
- Q4_K_M
- Q5_K_M
- Q6_K
- Q8_0

These are planned outputs only. Quantization begins after the final trained checkpoint is selected and validated.

## Repository layout

- `configs/`: reproducible training and evaluation configuration
- `data/`: dataset manifests and preprocessing metadata (not private or unlicensed source dumps)
- `src/`: project implementation
- `scripts/`: training, evaluation, conversion, and release automation
- `tests/`: automated validation
- `quantization/`: GGUF release specifications and manifests
- `benchmarks/`: evaluation harness and result records

## Principles

- Verify licenses and provenance before training or redistribution.
- Keep benchmark test data out of training data.
- Compare against the original base model under identical conditions.
- Publish measured results, limitations, tool versions, and checksums.
- Never label an unmodified base checkpoint as PebbleCode.

## License

A project license will be selected after reviewing the base-model and dataset licenses. Until then, redistribution terms for model artifacts are not established.
