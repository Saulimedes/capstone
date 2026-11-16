variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "cluster_name" {
  type    = string
  default = "capstone"
}

variable "cluster_version" {
  type    = string
  default = "1.33"
}

variable "vpc_cidr" {
  type    = string
  default = "10.30.0.0/16"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["t3.large"]
}

variable "node_desired_size" {
  description = "Initial node count. A new AWS account allows 5 vCPUs, so 2 nodes fit. Capstone 6 (Istio sidecars) needs 3, which needs a quota increase."
  type        = number
  default     = 2
}

variable "public_endpoint_cidrs" {
  description = "Who may reach the Kubernetes API. The default is open because GitLab.com runners have no fixed IP. Restrict it if your runner does."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "gitlab_url" {
  type    = string
  default = "https://gitlab.com"
}

variable "gitlab_project_paths" {
  description = "GitLab projects (group/project) whose pipelines may assume the platform role"
  type        = list(string)
}

variable "gitlab_branch" {
  type    = string
  default = "main"
}

variable "gitlab_oidc_provider_arn" {
  description = "Output gitlab_oidc_provider_arn of the capstone 3 bootstrap stack"
  type        = string
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
