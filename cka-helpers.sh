#!/bin/bash
# CKA Exam Helper - Quick aliases and functions
# Source this file: source cka-helpers.sh

# Short aliases
alias k=kubectl
alias kg='kubectl get'
alias kgp='kubectl get pods'
alias kgpo='kubectl get pods -o wide'
alias kgn='kubectl get nodes'
alias kgns='kubectl get namespaces'
alias kgsvc='kubectl get services'
alias kgcm='kubectl get configmaps'
alias kgsec='kubectl get secrets'
alias kgdep='kubectl get deployments'
alias kgall='kubectl get all'
alias kgA='kubectl get all -A'

# Describe
alias kd='kubectl describe'
alias kdp='kubectl describe pod'
alias kdn='kubectl describe node'

# Logs
alias kl='kubectl logs'
alias klo='kubectl logs -f'

# Execute
alias kx='kubectl exec -it'

# Edit
alias ke='kubectl edit'
alias ked='kubectl edit deployment'

# Delete
alias kdel='kubectl delete'

# Create with dry-run (exam saver!)
export do="--dry-run=client -o yaml"

# Quick create commands (exam helpers)
krun() { kubectl run "$1" --image="${2:-nginx}" $do; }
kdeploy() { kubectl create deployment "$1" --image="${2:-nginx}" $do; }
kexpose() { kubectl expose deployment "$1" --port="${2:-80}" --target-port="${3:-80}" $do; }

# Context helpers
kctx() { kubectl config use-context "$1"; }
kctx-list() { kubectl config get-contexts; }

# Debug helpers
kshell() { kubectl exec -it "$1" -- /bin/sh; }
kbash() { kubectl exec -it "$1" -- /bin/bash; }
klogs() { kubectl logs -f "$1" ${2:--c} ${3:-""}; }

# Wait helpers
kwait() { kubectl wait --for=condition=ready pod -l "$1" --timeout=60s; }

# Resource usage
ktop() { kubectl top pods -A; }
knotop() { kubectl top nodes; }

# Output message
echo "CKA helpers loaded! Available shortcuts:"
echo "  k, kg, kgp, kgn, kd, kl, kx, ke - basic aliases"
echo "  krun, kdeploy, kexpose - quick create with --dry-run"
echo "  do - env var for --dry-run=client -o yaml"
echo ""
echo "Example: krun mypod nginx | k apply -f -"
echo "Example: kdeploy mydep nginx | k apply -f -"
