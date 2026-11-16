resource "tls_private_key" "gateway" {
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "tls_self_signed_cert" "gateway" {
  private_key_pem       = tls_private_key.gateway.private_key_pem
  validity_period_hours = 8760
  early_renewal_hours   = 720
  allowed_uses          = ["digital_signature", "server_auth"]
  dns_names             = [var.gateway_host]

  subject {
    common_name  = var.gateway_host
    organization = "DevSecOps Capstone"
  }
}

resource "aws_kms_key" "tls" {
  description             = "Encrypts the gateway certificate in Secrets Manager"
  enable_key_rotation     = true
  deletion_window_in_days = 7
}

resource "aws_secretsmanager_secret" "tls" {
  name                    = var.tls_secret_name
  kms_key_id              = aws_kms_key.tls.arn
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "tls" {
  secret_id = aws_secretsmanager_secret.tls.id
  secret_string = jsonencode({
    "tls.crt" = tls_self_signed_cert.gateway.cert_pem
    "tls.key" = tls_private_key.gateway.private_key_pem
  })
}

data "aws_iam_policy_document" "eso_tls" {
  statement {
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
    resources = [aws_secretsmanager_secret.tls.arn]
  }
  statement {
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.tls.arn]
  }
}

resource "aws_iam_role_policy" "eso_tls" {
  name   = "read-istio-gateway-tls"
  role   = "${var.cluster_name}-eso-secrets-reader"
  policy = data.aws_iam_policy_document.eso_tls.json
}
