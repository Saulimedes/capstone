output "reader_role_arn" {
  value = aws_iam_role.reader.arn
}

output "update_secret_command" {
  value = "aws secretsmanager put-secret-value --secret-id ${var.secret_name} --secret-string '{\"value\":\"rotated-value\"}'"
}
