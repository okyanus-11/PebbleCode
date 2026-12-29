# GGUF Quantization Release

This directory defines the release contract for the six planned PebbleCode GGUF variants. It does not contain model weights.

## Planned artifacts

| Quantization | Filename |
|---|---|
| Q2_K | `PebbleCode-1.5B-Q2_K.gguf` |
| Q3_K_M | `PebbleCode-1.5B-Q3_K_M.gguf` |
| Q4_K_M | `PebbleCode-1.5B-Q4_K_M.gguf` |
| Q5_K_M | `PebbleCode-1.5B-Q5_K_M.gguf` |
| Q6_K | `PebbleCode-1.5B-Q6_K.gguf` |
| Q8_0 | `PebbleCode-1.5B-Q8_0.gguf` |

Q4_K_M is the intended default recommendation, subject to evaluation.

## Release gates

Every artifact must be generated from the same finalized PebbleCode checkpoint and must:

1. Pass GGUF metadata and tensor validation.
2. Load in a compatible inference runtime.
3. Complete a fixed smoke-test prompt set.
4. Have its exact byte size and SHA-256 checksum recorded.
5. Be traceable to the source checkpoint revision and quantizer version.

Do not upload placeholders, empty files, or quantizations of the original base model under the PebbleCode name.

## Manifest

Update `manifest.json` only with measured values from actual artifacts. Keep unavailable fields null; never estimate checksums or file sizes.
