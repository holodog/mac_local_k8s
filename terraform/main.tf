terraform {
  required_version = ">= 1.0.0"

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.4"
    }
    null = {
      source  = "null"
      version = "~> 3.2"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

provider "local" {}

provider "null" {}

# Create cluster config file
resource "local_file" "kind_config" {
  filename = "${path.module}/kind-cluster-config.yaml"
  content  = <<-EOT
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: ${var.cluster_name}
nodes:
  - role: control-plane
    kubeadmConfigPatches:
      - |
        kind: InitConfiguration
        nodeRegistration:
          kubeletExtraArgs:
            node-labels: "ingress-ready=true"
    extraPortMappings:
      - containerPort: 6443
        hostPort: 6443
        protocol: TCP
      - containerPort: 80
        hostPort: 8080
        protocol: TCP
      - containerPort: 443
        hostPort: 8443
        protocol: TCP
  - role: worker
  - role: worker
EOT
}

# Create the kind cluster using null_resource
resource "null_resource" "kind_cluster" {
  triggers = {
    cluster_name = var.cluster_name
    config_hash  = local_file.kind_config.content_md5
  }

  # Check if cluster exists
  provisioner "local-exec" {
    command = <<-EOT
      export KIND_EXPERIMENTAL_PROVIDER=podman
      if kind get clusters 2>/dev/null | grep -q "^${var.cluster_name}$"; then
        echo "Cluster ${var.cluster_name} already exists"
      else
        kind create cluster --config ${local_file.kind_config.filename}
      fi
    EOT
  }

  # Delete cluster when resource is destroyed
  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      export KIND_EXPERIMENTAL_PROVIDER=podman
      kind delete cluster --name ${self.triggers.cluster_name} 2>/dev/null || true
    EOT
  }

  depends_on = [local_file.kind_config]
}

# Wait for cluster to be ready
resource "null_resource" "wait_for_cluster" {
  provisioner "local-exec" {
    command = <<-EOT
      echo "Waiting for cluster to be ready..."
      until kubectl cluster-info --context kind-${var.cluster_name} > /dev/null 2>&1; do
        sleep 2
      done
      echo "Cluster is ready!"
    EOT
  }

  depends_on = [null_resource.kind_cluster]
}

# Create practice namespaces
resource "kubernetes_namespace" "practice" {
  metadata {
    name = "cka-practice"
  }

  depends_on = [null_resource.wait_for_cluster]
}

resource "kubernetes_namespace" "dev" {
  metadata {
    name = "dev"
  }

  depends_on = [null_resource.wait_for_cluster]
}

resource "kubernetes_namespace" "staging" {
  metadata {
    name = "staging"
  }

  depends_on = [null_resource.wait_for_cluster]
}

resource "kubernetes_namespace" "production" {
  metadata {
    name = "production"
  }

  depends_on = [null_resource.wait_for_cluster]
}

# Install metrics-server using Helm
resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  version    = "3.12.0"
  namespace  = "kube-system"

  set {
    name  = "args[0]"
    value = "--kubelet-insecure-tls"
  }

  set {
    name  = "args[1]"
    value = "--kubelet-preferred-address-types=InternalIP,Hostname,InternalDNS,ExternalDNS,ExternalIP"
  }

  depends_on = [kubernetes_namespace.practice]
}

# Install nginx ingress controller using Helm
resource "helm_release" "nginx_ingress" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.10.0"
  namespace  = "ingress-nginx"

  set {
    name  = "controller.kind"
    value = "DaemonSet"
  }

  set {
    name  = "controller.hostNetwork"
    value = "true"
  }

  set {
    name  = "controller.hostPort.enabled"
    value = "true"
  }

  depends_on = [helm_release.metrics_server]
}
