locals {
  gitlab_host = replace(var.gitlab_url, "https://", "")
}

data "aws_iam_policy_document" "gitlab_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [var.gitlab_oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gitlab_host}:aud"
      values   = [var.gitlab_url]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gitlab_host}:sub"
      values   = [for p in var.gitlab_project_paths : "project_path:${p}:ref_type:branch:ref:${var.gitlab_branch}"]
    }
  }
}

resource "aws_iam_role" "gitlab_platform" {
  name                 = "${var.cluster_name}-gitlab-platform"
  assume_role_policy   = data.aws_iam_policy_document.gitlab_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "gitlab_platform_admin" {
  role       = aws_iam_role.gitlab_platform.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
