# Terraform CKA Playground

## Prerequisites

```bash
# Install Podman (CLI tool)
brew install podman

# Initialize and start Podman machine (required for macOS)
podman machine init --memory 4096 --cpus 2
podman machine start

# Install kind
brew install kind

# Install Terraform
brew install terraform

# Install kubectl and helm
brew install kubectl helm
```

## Quick Start

```bash
cd terraform

# Set Podman as the container runtime (REQUIRED for macOS)
export KIND_EXPERIMENTAL_PROVIDER=podman

# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply -auto-approve

# Fix kubeconfig (Podman uses 0.0.0.0, but cert uses 127.0.0.1)
kubectl config set-cluster kind-cka-playground --server=https://127.0.0.1:6443

# Verify cluster
kubectl get nodes
kubectl cluster-info
```

## Important Notes for macOS/Podman

1. **Port Mapping**: Due to rootless Podman restrictions, ports 80 and 443 are mapped to 8080 and 8443 on the host:
   - Host port 8080 → Container port 80
   - Host port 8443 → Container port 443

2. **Kubeconfig Fix**: After cluster creation, update the server address:
   ```bash
   kubectl config set-cluster kind-cka-playground --server=https://127.0.0.1:6443
   ```

3. **Helm Installs**: The Terraform helm releases may complete before the cluster is fully ready. Install manually if needed:
   ```bash
   helm install metrics-server metrics-server/metrics-server \
     --namespace kube-system \
     --set 'args[0]=--kubelet-insecure-tls'

   helm install ingress-nginx ingress-nginx/ingress-nginx \
     --namespace ingress-nginx --create-namespace
   ```

## Outputs

After apply:
```
cluster_name    = cka-playground
cluster_context = kind-cka-playground
cluster_endpoint = https://localhost:6443
```

## Destroy Cluster

```bash
# Via Terraform
cd terraform
terraform destroy -auto-approve

# Or via kind directly
export KIND_EXPERIMENTAL_PROVIDER=podman
kind delete cluster --name cka-playground
```

## Architecture

```
cka-playground cluster:
├── control-plane (port 6443)
├── worker-1
└── worker-2

Port mappings:
├── 6443 → 6443 (API server)
├── 8080 → 80   (HTTP ingress)
└── 8443 → 443  (HTTPS ingress)

Installed add-ons:
├── metrics-server (kubectl top)
└── nginx-ingress (ingress scenarios)

Practice namespaces:
├── cka-practice
├── dev
├── staging
└── production
```

## Useful Commands

```bash
# View cluster state
terraform state list

# View outputs
terraform output

# View cluster info
kubectl cluster-info
kubectl get nodes -o wide

# Check metrics
kubectl top nodes
kubectl top pods -A

# Practice namespace switching
kubectl config set-context --current --namespace=cka-practice
```

## CKA Practice Scenarios

### Cluster Architecture
```bash
# View control plane components
kubectl get pods -n kube-system

# Practice etcd backup/restore
ETCD_POD=$(kubectl get pods -n kube-system -l component=etcd -o jsonpath='{.items[0].metadata.name}')
kubectl exec -n kube-system $ETCD_POD -- etcdctl snapshot save /tmp/snapshot.db
```

### Workloads & Scheduling
```bash
# Create deployments
kubectl create deployment nginx --image=nginx --replicas=3 -n cka-practice
kubectl rollout status deployment/nginx -n cka-practice

# Practice taints and tolerations
kubectl taint nodes cka-playground-worker key=value:NoSchedule
```

### Services & Networking
```bash
# Test ingress
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: test-ingress
  namespace: cka-practice
spec:
  ingressClassName: nginx
  rules:
  - host: test.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: nginx
            port:
              number: 80
EOF
```

### Troubleshooting
```bash
# Check pod logs
kubectl logs -f <pod-name> -n <namespace>

# Debug containers
kubectl exec -it <pod-name> -n <namespace> -- /bin/bash

# View events
kubectl get events --sort-by='.lastTimestamp' -n <namespace>
```

## Troubleshooting

### Podman not running
```bash
podman machine list
podman machine start
```

### Cluster creation fails with port error
```bash
# Error: rootlessport cannot expose privileged port
# Solution: Use ports >= 1024 (already configured in main.tf)
```

### kubectl shows certificate error
```bash
# Error: x509: certificate is valid for ..., not 0.0.0.0
# Solution: Update kubeconfig server address
kubectl config set-cluster kind-cka-playground --server=https://127.0.0.1:6443
```

### Helm releases fail
```bash
# Cluster might not be ready, install manually:
helm install metrics-server metrics-server/metrics-server \
  --namespace kube-system --set 'args[0]=--kubelet-insecure-tls'

helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx --create-namespace
```

### Terraform state issues
```bash
# Refresh state from actual infrastructure
terraform refresh

# Import existing cluster
terraform import null_resource.kind_cluster <cluster-name>
```

## File Structure

```
terraform/
├── main.tf           # Cluster and resource definitions
├── variables.tf      # Input variables
├── outputs.tf        # Output values
├── README.md         # This file
└── kind-cluster-config.yaml  # Generated by Terraform
```
