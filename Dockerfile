# syntax=docker/dockerfile:1
#
# Qwen3-Embedding-4B baked into a HuggingFace Text-Embeddings-Inference image.
#
# Why this exists: a stock TEI pod on RunPod re-downloads the ~8 GB model on
# every launch, making cold-start 20-30 min and unreliable (see the /runpod
# skill's runpod_pod_setup.md, 2026-05-22). Baking the model into the image
# turns cold-start into a pure image pull (~3-5 min on RunPod's backbone).
#
# Built per CUDA arch by .github/workflows/build.yml — the TEI server binary
# is arch-specific, the model weights are not, so the matrix varies only the
# base image. GHCR dedupes the shared ~8 GB model layer across all tags.

ARG TEI_BASE=ghcr.io/huggingface/text-embeddings-inference:89-1.9

# ---- stage 1: download the model (arch-independent) ----
FROM python:3.11-slim AS model
ARG MODEL_ID=Qwen/Qwen3-Embedding-4B
RUN pip install --no-cache-dir "huggingface_hub[hf_transfer]"
ENV HF_HUB_ENABLE_HF_TRANSFER=1
# Full snapshot — keep every file so TEI finds config.json, the safetensors,
# tokenizer files, and the sentence-transformers pooling config (1_Pooling/).
RUN python -c "from huggingface_hub import snapshot_download; snapshot_download('${MODEL_ID}', cache_dir='/models')"

# ---- stage 2: bake into the TEI server image ----
FROM ${TEI_BASE}
COPY --from=model /models /data
# TEI reads ALL config from env vars. Bake the correct values in so a RunPod
# pod needs zero arguments — and pooling can never be misconfigured.
#   HF_HUB_OFFLINE=1  -> TEI uses the baked cache only, never touches the network
#   POOLING=last-token -> required for Qwen3-Embedding (quality-critical)
#   PORT=3000          -> non-root TEI user cannot bind privileged ports (<1024)
ENV HUGGINGFACE_HUB_CACHE=/data \
    HF_HUB_OFFLINE=1 \
    MODEL_ID=Qwen/Qwen3-Embedding-4B \
    POOLING=last-token \
    DTYPE=float16 \
    PORT=3000 \
    MAX_CLIENT_BATCH_SIZE=256
