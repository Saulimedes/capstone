output "cluster_name" {
  value = module.eks.cluster_name
}

output "configure_kubectl" {
  value = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "gitlab_platform_role_arn" {
  description = "CI/CD variable AWS_ROLE_ARN for capstones 4, 5 and 6"
  value       = aws_iam_role.gitlab_platform.arn
}
