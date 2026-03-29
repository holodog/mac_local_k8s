# CKA Kubernetes Playground - Podman + kind

## Overview

Terraform-based Kubernetes playground for CKA exam preparation using **Podman** (no Docker required).

## Quick Start

### Spin Up Cluster

```bash
# From this directory
./bootstrap.sh

# Or manual steps:
export KIND_EXPERIMENTAL_PROVIDER=podman
podman machine start  # If not running
cd terraform
terraform init
terraform apply -auto-approve

# Fix kubeconfig (required for Podman on macOS)
kubectl config set-cluster kind-cka-playground --server=https://127.0.0.1:6443
```

### Shutdown Cluster

```bash
cd terraform
terraform destroy -auto-approve

# Or directly:
export KIND_EXPERIMENTAL_PROVIDER=podman
kind delete cluster --name cka-playground
```

## Files

| File | Purpose |
|------|---------|
| `terraform/` | Terraform IaC configuration |
| `bootstrap.sh` | One-command setup script |
| `cka-helpers.sh` | Shell aliases for exam speed |
| `.gitignore` | Excludes Terraform state |

## Cluster Info

- **Kubernetes**: v1.35.0
- **Nodes**: 3 (1 control-plane + 2 workers)
- **Add-ons**: metrics-server, nginx-ingress
- **Namespaces**: cka-practice, dev, staging, production

## Usage

```bash
# Verify cluster
kubectl get nodes
kubectl cluster-info

# Practice commands
kubectl create deployment nginx --image=nginx -n cka-practice
kubectl top nodes

# Destroy when done
terraform destroy -auto-approve
```

---
See `terraform/README.md` for detailed documentation.
