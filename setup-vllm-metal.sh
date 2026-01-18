#!/bin/bash
# vLLM Metal Setup Script for Mac Silicon
# This script sets up vLLM with Metal support for Apple Silicon (M1/M2/M3/M4)

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
print_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Configuration
VENV_PATH="${VLLM_METAL_VENV:-$HOME/.venv-vllm-metal}"
PYTHON_VERSION="${VLLM_METAL_PYTHON:-3.12}"
VLLM_VERSION="0.13.0"

echo ""
echo "=================================================="
echo "  vLLM Metal Setup for Mac Silicon"
echo "=================================================="
echo ""

# Step 1: Verify platform
print_status "Checking platform compatibility..."

ARCH=$(uname -m)
OS=$(uname -s)

if [[ "$ARCH" != "arm64" ]]; then
    print_error "This script requires Apple Silicon (arm64). Detected: $ARCH"
    exit 1
fi

if [[ "$OS" != "Darwin" ]]; then
    print_error "This script requires macOS (Darwin). Detected: $OS"
    exit 1
fi

print_success "Platform verified: Apple Silicon ($ARCH) on macOS"

# Step 2: Check/Install uv package manager
print_status "Checking for uv package manager..."

if ! command -v uv &> /dev/null; then
    print_warning "uv not found. Installing uv package manager..."
    curl -LsSf https://astral.sh/uv/install.sh | sh

    # Add uv to PATH for current session
    export PATH="$HOME/.local/bin:$PATH"

    if ! command -v uv &> /dev/null; then
        print_error "Failed to install uv. Please install manually: https://docs.astral.sh/uv/"
        exit 1
    fi
fi

UV_VERSION=$(uv --version)
print_success "uv is available: $UV_VERSION"

# Step 3: Create virtual environment
print_status "Creating virtual environment at $VENV_PATH..."

if [[ -d "$VENV_PATH" ]]; then
    print_warning "Virtual environment already exists at $VENV_PATH"
    read -p "Do you want to recreate it? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "$VENV_PATH"
        uv venv "$VENV_PATH" --python "$PYTHON_VERSION"
        print_success "Virtual environment recreated"
    else
        print_status "Using existing virtual environment"
    fi
else
    uv venv "$VENV_PATH" --python "$PYTHON_VERSION"
    print_success "Virtual environment created"
fi

# Step 4: Activate virtual environment
print_status "Activating virtual environment..."
source "$VENV_PATH/bin/activate"
print_success "Virtual environment activated"

# Step 5: Install vLLM from source
print_status "Installing vLLM $VLLM_VERSION..."

TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

print_status "Downloading vLLM source..."
curl -OL "https://github.com/vllm-project/vllm/releases/download/v${VLLM_VERSION}/vllm-${VLLM_VERSION}.tar.gz"

print_status "Extracting vLLM..."
tar xf "vllm-${VLLM_VERSION}.tar.gz"
cd "vllm-${VLLM_VERSION}"

print_status "Installing vLLM CPU requirements..."
uv pip install -r requirements/cpu.txt

print_status "Installing vLLM..."
uv pip install .

cd "$HOME"
rm -rf "$TEMP_DIR"
print_success "vLLM $VLLM_VERSION installed"

# Step 6: Install vLLM-Metal plugin
print_status "Installing vLLM-Metal plugin..."

# Use the automated installer from vllm-metal project
uv pip install vllm-metal || {
    print_warning "PyPI install failed, trying from GitHub releases..."
    # Fallback: try to get latest release from GitHub
    LATEST_RELEASE=$(curl -sL https://api.github.com/repos/vllm-project/vllm-metal/releases/latest | grep '"tag_name"' | head -1 | cut -d'"' -f4)
    if [[ -n "$LATEST_RELEASE" ]]; then
        VERSION=${LATEST_RELEASE#v}
        uv pip install "https://github.com/vllm-project/vllm-metal/releases/download/${LATEST_RELEASE}/vllm_metal-${VERSION}-py3-none-any.whl"
    else
        print_error "Failed to install vllm-metal. Please install manually."
        exit 1
    fi
}
print_success "vLLM-Metal plugin installed"

# Step 7: Install additional dependencies
print_status "Installing MLX and additional dependencies..."
uv pip install mlx torch
print_success "Dependencies installed"

# Step 8: Verify installation
print_status "Verifying installation..."

python -c "
import sys
try:
    from vllm import LLM
    print('vLLM imported successfully')
except ImportError as e:
    print(f'vLLM import failed: {e}')
    sys.exit(1)

try:
    import mlx.core as mx
    device = mx.default_device()
    print(f'MLX default device: {device}')
except ImportError as e:
    print(f'MLX import failed: {e}')
    sys.exit(1)
"

if [[ $? -eq 0 ]]; then
    print_success "Installation verified successfully!"
else
    print_error "Installation verification failed"
    exit 1
fi

# Step 9: Create activation helper script
ACTIVATE_SCRIPT="$VENV_PATH/activate-vllm-metal.sh"
cat > "$ACTIVATE_SCRIPT" << 'ACTIVATE_EOF'
#!/bin/bash
# Activate vLLM Metal environment

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/bin/activate"

# Load environment variables if .env.vllm-metal exists
if [[ -f "$HOME/.env.vllm-metal" ]]; then
    set -a
    source "$HOME/.env.vllm-metal"
    set +a
    echo "Loaded environment from ~/.env.vllm-metal"
fi

echo "vLLM Metal environment activated"
echo "Python: $(which python)"
echo "vLLM version: $(python -c 'import vllm; print(vllm.__version__)' 2>/dev/null || echo 'unknown')"
ACTIVATE_EOF
chmod +x "$ACTIVATE_SCRIPT"

echo ""
echo "=================================================="
print_success "vLLM Metal setup complete!"
echo "=================================================="
echo ""
echo "To activate the environment:"
echo "  source $VENV_PATH/activate-vllm-metal.sh"
echo ""
echo "Or add to your shell profile:"
echo "  export PATH=\"$VENV_PATH/bin:\$PATH\""
echo ""
echo "To start a vLLM server with Metal:"
echo "  vllm serve mlx-community/Llama-3.2-1B-Instruct-4bit --device metal --max-model-len 2048"
echo ""
echo "See README.md for more examples and configuration options."
echo ""
