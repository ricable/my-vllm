# vLLM Metal Setup for Mac Silicon

Run vLLM on your Mac Silicon (M1/M2/M3/M4) using GPU acceleration via Metal.

## Requirements

- **Hardware**: Apple Silicon Mac (M1, M2, M3, or M4)
- **OS**: macOS (Darwin)
- **Python**: 3.9+ (3.12 recommended)
- **RAM**: 8GB minimum, 16GB+ recommended

## Quick Start

### 1. Run the Setup Script

```bash
./setup-vllm-metal.sh
```

This script will:
- Verify your Mac Silicon platform
- Install the `uv` package manager (if needed)
- Create a virtual environment at `~/.venv-vllm-metal`
- Install vLLM 0.13.0 from source
- Install the vLLM-Metal plugin
- Install MLX for Metal acceleration

### 2. Activate the Environment

```bash
source ~/.venv-vllm-metal/activate-vllm-metal.sh
```

Or add to your shell profile (`~/.zshrc` or `~/.bashrc`):

```bash
export PATH="$HOME/.venv-vllm-metal/bin:$PATH"
```

### 3. Start a vLLM Server

```bash
vllm serve mlx-community/Llama-3.2-1B-Instruct-4bit --device metal --max-model-len 2048
```

### 4. Test the API

```bash
curl http://localhost:8000/v1/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "mlx-community/Llama-3.2-1B-Instruct-4bit",
    "prompt": "Hello, world!",
    "max_tokens": 50
  }'
```

## Configuration

Copy the environment file to your home directory and customize:

```bash
cp .env.vllm-metal ~/.env.vllm-metal
```

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `VLLM_METAL_MEMORY_FRACTION` | `"auto"` | KV cache memory (0.0-1.0 or "auto") |
| `VLLM_METAL_USE_MLX` | `"1"` | Enable MLX backend (1=on, 0=off) |
| `VLLM_MLX_DEVICE` | `"gpu"` | Device: "gpu" or "cpu" |
| `VLLM_METAL_BLOCK_SIZE` | `16` | Tokens per cache block |
| `VLLM_METAL_DEBUG` | `"0"` | Debug logging (1=enabled) |

### Memory Presets

**8GB RAM Mac (memory-constrained):**
```bash
export VLLM_METAL_MEMORY_FRACTION=0.6
export VLLM_METAL_BLOCK_SIZE=8
```

**16GB RAM Mac (balanced):**
```bash
export VLLM_METAL_MEMORY_FRACTION=0.75
export VLLM_METAL_BLOCK_SIZE=16
```

**32GB+ RAM Mac (high-performance):**
```bash
export VLLM_METAL_MEMORY_FRACTION=0.85
export VLLM_METAL_BLOCK_SIZE=32
```

## Examples

### Start Server with Helper Script

```bash
./examples/serve_model.sh
# Or with a specific model:
./examples/serve_model.sh mlx-community/Llama-3.2-3B-Instruct-4bit
```

### Test the API

```bash
./examples/test_api.sh
```

### Python Client

```bash
python examples/python_client.py
```

## Recommended Models

Models optimized for MLX on Mac Silicon:

| Model | Size | RAM Required |
|-------|------|--------------|
| `mlx-community/Llama-3.2-1B-Instruct-4bit` | ~1GB | 8GB+ |
| `mlx-community/Llama-3.2-3B-Instruct-4bit` | ~2GB | 8GB+ |
| `mlx-community/Meta-Llama-3.1-8B-Instruct-4bit` | ~5GB | 16GB+ |
| `mlx-community/Mistral-7B-Instruct-v0.3-4bit` | ~4GB | 16GB+ |
| `mlx-community/Qwen2.5-7B-Instruct-4bit` | ~4GB | 16GB+ |

## Troubleshooting

### Platform Not Supported
```bash
# Verify you're on Apple Silicon
uname -m  # Should return: arm64
```

### MLX Not Found
```bash
# Reinstall MLX
source ~/.venv-vllm-metal/bin/activate
uv pip install --force-reinstall mlx
```

### Out of Memory
- Reduce `VLLM_METAL_MEMORY_FRACTION` (e.g., 0.5)
- Use a smaller model (1B or 3B instead of 7B)
- Reduce `--max-model-len`

### Metal Device Unavailable
```bash
# Check MLX device
python -c "import mlx.core as mx; print(mx.default_device())"
```

### Server Not Responding
```bash
# Check if server is running
curl http://localhost:8000/health
```

## Manual Installation

If the setup script doesn't work, install manually:

```bash
# 1. Install uv
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. Create virtual environment
uv venv ~/.venv-vllm-metal --python 3.12
source ~/.venv-vllm-metal/bin/activate

# 3. Install vLLM
curl -OL https://github.com/vllm-project/vllm/releases/download/v0.13.0/vllm-0.13.0.tar.gz
tar xf vllm-0.13.0.tar.gz
cd vllm-0.13.0
uv pip install -r requirements/cpu.txt
uv pip install .
cd ..

# 4. Install vLLM-Metal
uv pip install vllm-metal mlx torch
```

## API Endpoints

Once the server is running, these endpoints are available:

- `GET /health` - Health check
- `GET /v1/models` - List available models
- `POST /v1/completions` - Text completions
- `POST /v1/chat/completions` - Chat completions
- `POST /v1/embeddings` - Text embeddings (if supported by model)

## Resources

- [vLLM-Metal GitHub](https://github.com/vllm-project/vllm-metal)
- [vLLM Documentation](https://docs.vllm.ai/)
- [MLX Documentation](https://ml-explore.github.io/mlx/)
- [MLX Community Models](https://huggingface.co/mlx-community)
