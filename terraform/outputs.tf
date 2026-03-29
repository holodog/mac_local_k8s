output "cluster_name" {
  description = "Name of the created cluster"
  value       = var.cluster_name
}

output "cluster_endpoint" {
  description = "Kubernetes API server endpoint"
  value       = "https://localhost:${var.control_plane_port}"
  sensitive   = false
}

output "cluster_context" {
  description = "kubectl context name"
  value       = "kind-${var.cluster_name}"
}

output "kubeconfig_path" {
  description = "Path to kubeconfig file"
  value       = "~/.kube/config"
}

output "practice_namespaces" {
  description = "Created namespaces for CKA practice"
  value       = ["cka-practice", "dev", "staging", "production"]
}

output "quick_start_commands" {
  description = "Useful commands to get started"
  value = [
    "kubectl cluster-info",
    "kubectl get nodes",
    "kubectl get namespaces",
    "kubectl top nodes",
    "kubectl top pods -A"
  ]
}
