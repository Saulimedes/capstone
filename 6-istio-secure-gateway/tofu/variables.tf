variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "cluster_name" {
  type    = string
  default = "capstone"
}

variable "istio_version" {
  type    = string
  default = "1.30.6"
}

variable "app_namespace" {
  type    = string
  default = "online-boutique"
}

variable "gateway_host" {
  description = "Host name in the certificate, the Gateway and the VirtualService"
  type        = string
  default     = "shop.capstone.example"
}

variable "gateway_allowed_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "tls_secret_name" {
  type    = string
  default = "capstone/istio-gateway-tls"
}

variable "gitops_repo_url" {
  type = string
}

variable "gitops_repo_revision" {
  type    = string
  default = "main"
}

variable "gitops_repo_path" {
  type    = string
  default = "6-istio-secure-gateway/manifests"
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
