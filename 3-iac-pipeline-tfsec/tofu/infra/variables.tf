variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "project" {
  description = "Prefix for every name. Keep it identical to the project variable of the bootstrap stack."
  type        = string
  default     = "capstone"
}

variable "vpc_cidr" {
  type    = string
  default = "10.20.0.0/16"
}

variable "tags" {
  type    = map(string)
  default = { Project = "devsecops-capstone", ManagedBy = "opentofu" }
}
