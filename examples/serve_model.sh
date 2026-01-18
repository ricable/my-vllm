#!/bin/bash
# Example: Start a vLLM server with Metal on Mac Silicon
#
# Usage:
#   ./serve_model.sh                           # Use default model
#   ./serve_model.sh mlx-community/model-name  # Use specific model
#   MODEL=my-model MAX_LEN=4096 ./serve_model.sh  # With env vars

set -e

# Configuration
MODEL="${1:-${MODEL:-mlx-community/Llama-3.2-1B-Instruct-4bit}}"
MAX_MODEL_LEN="${MAX_LEN:-2048}"
HOST="${VLLM_HOST:-127.0.0.1}"
PORT="${VLLM_PORT:-8000}"

echo "=================================================="
echo "  vLLM Metal Server"
echo "=================================================="
echo ""
echo "Model:      $MODEL"
echo "Max Length: $MAX_MODEL_LEN"
echo "Server:     http://${HOST}:${PORT}"
echo ""
echo "API Endpoints:"
echo "  - Completions:  http://${HOST}:${PORT}/v1/completions"
echo "  - Chat:         http://${HOST}:${PORT}/v1/chat/completions"
echo "  - Models:       http://${HOST}:${PORT}/v1/models"
echo ""
echo "Starting server..."
echo ""

vllm serve "$MODEL" \
    --device metal \
    --max-model-len "$MAX_MODEL_LEN" \
    --host "$HOST" \
    --port "$PORT"
