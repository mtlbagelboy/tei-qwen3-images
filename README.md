# tei-qwen3-images

Qwen3-Embedding-4B baked into HuggingFace Text-Embeddings-Inference images, so
a RunPod TEI pod cold-starts from a pure image pull instead of re-downloading
the ~8 GB model every launch.

Consumed by the `/runpod` Claude Code skill (`launch_tei.py`).

## Images

`ghcr.io/joebagel/tei-qwen3-embedding-4b:<tag>` — one per CUDA arch:

| tag      | base TEI image | GPUs |
|----------|----------------|------|
| `89`     | `89-1.9`       | L40S, RTX 4090 (Ada, CC 8.9) |
| `86`     | `86-1.9`       | A40, RTX A6000, RTX A5000 (Ampere CC 8.6) |
| `ampere` | `1.9`          | A100, A30 (Ampere CC 8.0) |
| `hopper` | `hopper-1.9`   | H100 (Hopper, CC 9.0) |

All config (`MODEL_ID`, `POOLING=last-token`, `PORT=3000`, `DTYPE=float16`,
`HF_HUB_OFFLINE=1`) is baked as ENV — a pod needs zero arguments.

## Rebuilding

Push to `main`, or run the `build-tei-qwen3` workflow manually. To move to a
newer TEI release, bump the `1.9` version in `.github/workflows/build.yml`.
