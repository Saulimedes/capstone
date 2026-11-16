variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "project" {
  description = "Prefix for every name. Keep it identical to the project variable of the infra stack."
  type        = string
  default     = "capstone"
}

variable "gitlab_url" {
  type    = string
  default = "https://gitlab.com"
}

variable "gitlab_project_path" {
  description = "GitLab project that may assume the CI role, as group/project"
  type        = string
}

variable "gitlab_branch" {
  description = "Only pipelines on this branch can assume the CI role"
  type        = string
  default     = "main"
}

variable "existing_oidc_provider_arn" {
  description = "AWS allows one OIDC provider per URL and account. Set this if the account already has one for GitLab."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
