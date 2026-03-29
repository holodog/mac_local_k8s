variable "cluster_name" {
  description = "Name of the kind cluster"
  type        = string
  default     = "cka-playground"
}

variable "worker_count" {
  description = "Number of worker nodes"
  type        = number
  default     = 2
}

variable "control_plane_port" {
  description = "Host port for Kubernetes API server"
  type        = number
  default     = 6443
}

variable "enable_ingress" {
  description = "Enable nginx ingress controller"
  type        = bool
  default     = true
}

variable "enable_metrics_server" {
  description = "Enable metrics-server for kubectl top"
  type        = bool
  default     = true
}
