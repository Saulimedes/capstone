variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "cluster_name" {
  type    = string
  default = "capstone"
}

variable "argocd_chart_version" {
  type    = string
  default = "7.7.11"
}

variable "gitops_repo_url" {
  description = "Git repository ArgoCD watches (the one that holds gitops-repo/)"
  type        = string
}

variable "gitops_repo_revision" {
  type    = string
  default = "main"
}

variable "gitops_repo_path" {
  description = "Folder with the kustomization. Adjust if gitops-repo/ is the root of its own repository."
  type        = string
  default     = "4-gitops-argocd-e2e/gitops-repo/online-boutique"
}

variable "gitops_repo_username" {
  type    = string
  default = "gitops"
}

variable "gitops_repo_token" {
  description = "Read-only deploy token for a private GitOps repository. Leave null for a public one."
  type        = string
  default     = null
  sensitive   = true
}

variable "gitops_repo_ssh_key" {
  description = "Read-only deploy key (private key, PEM) for a private repository over SSH. Then gitops_repo_url must be an SSH URL. Leave null to use the token or a public repository."
  type        = string
  default     = null
  sensitive   = true
}

variable "app_namespace" {
  type    = string
  default = "online-boutique"
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
