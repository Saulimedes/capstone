variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "cluster_name" {
  type    = string
  default = "capstone"
}

variable "eso_chart_version" {
  type    = string
  default = "2.12.0"
}

variable "secret_name" {
  type    = string
  default = "capstone/demo-app"
}

variable "reader_service_account" {
  type    = string
  default = "secrets-manager-reader"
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
  default = "5-external-secrets/manifests"
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
