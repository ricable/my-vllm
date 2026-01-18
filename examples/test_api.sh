#!/bin/bash
# Example: Test the vLLM API with various requests
#
# Make sure the vLLM server is running before executing this script.
# Start the server with: ./serve_model.sh

set -e

HOST="${VLLM_HOST:-127.0.0.1}"
PORT="${VLLM_PORT:-8000}"
BASE_URL="http://${HOST}:${PORT}"
MODEL="${MODEL:-mlx-community/Llama-3.2-1B-Instruct-4bit}"

echo "=================================================="
echo "  vLLM API Tests"
echo "=================================================="
echo ""
echo "Server: $BASE_URL"
echo "Model:  $MODEL"
echo ""

# Check if server is running
echo "Checking server health..."
if ! curl -s "${BASE_URL}/health" > /dev/null 2>&1; then
    echo "Error: Server is not running at ${BASE_URL}"
    echo "Start the server first: ./serve_model.sh"
    exit 1
fi
echo "Server is healthy!"
echo ""

# Test 1: List models
echo "----------------------------------------"
echo "Test 1: List available models"
echo "----------------------------------------"
curl -s "${BASE_URL}/v1/models" | python3 -m json.tool
echo ""

# Test 2: Simple completion
echo "----------------------------------------"
echo "Test 2: Text completion"
echo "----------------------------------------"
echo "Prompt: 'San Francisco is a'"
echo ""
curl -s "${BASE_URL}/v1/completions" \
    -H "Content-Type: application/json" \
    -d '{
        "model": "'"$MODEL"'",
        "prompt": "San Francisco is a",
        "max_tokens": 50,
        "temperature": 0.7
    }' | python3 -m json.tool
echo ""

# Test 3: Chat completion
echo "----------------------------------------"
echo "Test 3: Chat completion"
echo "----------------------------------------"
echo "Message: 'What is the capital of France?'"
echo ""
curl -s "${BASE_URL}/v1/chat/completions" \
    -H "Content-Type: application/json" \
    -d '{
        "model": "'"$MODEL"'",
        "messages": [
            {"role": "user", "content": "What is the capital of France? Answer in one word."}
        ],
        "max_tokens": 50,
        "temperature": 0.7
    }' | python3 -m json.tool
echo ""

# Test 4: Streaming completion
echo "----------------------------------------"
echo "Test 4: Streaming completion"
echo "----------------------------------------"
echo "Prompt: 'Count from 1 to 5:'"
echo ""
curl -s "${BASE_URL}/v1/completions" \
    -H "Content-Type: application/json" \
    -d '{
        "model": "'"$MODEL"'",
        "prompt": "Count from 1 to 5:",
        "max_tokens": 30,
        "stream": true
    }'
echo ""
echo ""

echo "=================================================="
echo "All tests completed!"
echo "=================================================="
