resource "aws_kms_key" "secrets" {
  description             = "Encrypts the demo secret in Secrets Manager"
  enable_key_rotation     = true
  deletion_window_in_days = 7
}

resource "aws_secretsmanager_secret" "app" {
  name                    = var.secret_name
  kms_key_id              = aws_kms_key.secrets.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id     = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({ value = "initial-value" })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
