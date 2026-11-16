output "state_bucket" {
  description = "CI/CD variable TF_STATE_BUCKET"
  value       = aws_s3_bucket.state.bucket
}

output "state_kms_key_arn" {
  description = "CI/CD variable TF_STATE_KMS_KEY_ARN"
  value       = aws_kms_key.state.arn
}

output "gitlab_iac_role_arn" {
  description = "CI/CD variable AWS_ROLE_ARN"
  value       = aws_iam_role.gitlab_iac.arn
}

output "gitlab_oidc_provider_arn" {
  description = "Reused by the cluster stack in capstone 4"
  value       = local.oidc_arn
}
