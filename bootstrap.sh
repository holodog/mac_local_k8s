#!/bin/bash
# Bootstrap script for Terraform CKA Playground
# Sets up all prerequisites and runs terraform apply

set -e

echo "=== CKA Terraform Playground Bootstrap ==="
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check Homebrew
if ! command -v brew &> /dev/null; then
    log_error "Homebrew required. Install: https://brew.sh"
    exit 1
fi

# Install prerequisites
log_info "Installing Podman..."
brew install podman

log_info "Installing kind..."
brew install kind

log_info "Installing Terraform..."
brew install terraform

log_info "Installing kubectl..."
brew install kubectl

log_info "Installing helm..."
brew install helm

# Setup Podman machine
log_info "Setting up Podman machine..."
# Clean up any existing machine that might be corrupted
if podman machine list 2>/dev/null | grep -q "default"; then
    log_info "Found existing Podman machine, checking status..."
    if podman machine list 2>/dev/null | grep -q "Running"; then
        log_info "Podman machine is already running"
    else
        log_info "Starting existing Podman machine..."
        podman machine start || log_warn "Podman machine was already running"
    fi
else
    log_info "Creating new Podman machine (Apple Silicon optimized)..."
    podman machine init --memory 4096 --cpus 2 --disk-size 50
    podman machine start
fi

# Verify Podman is running
log_info "Verifying Podman connection..."
podman info > /dev/null && log_info "Podman is running" || log_warn "Podman info check failed"

# Change to terraform directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/terraform"

# Set Podman as provider
export KIND_EXPERIMENTAL_PROVIDER=podman
echo "export KIND_EXPERIMENTAL_PROVIDER=podman" >> ~/.zshrc 2>/dev/null || true

log_info "Initializing Terraform..."
terraform init

log_info "Applying Terraform configuration..."
terraform apply -auto-approve

echo ""
log_info "=== Setup Complete! ==="
echo ""
terraform output
echo ""
log_info "Verify cluster:"
echo "  kubectl get nodes"
echo "  kubectl cluster-info"
echo ""
log_info "Destroy cluster:"
echo "  cd terraform && terraform destroy -auto-approve"
