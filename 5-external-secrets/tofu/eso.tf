resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  namespace        = "external-secrets"
  create_namespace = true
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  version          = var.eso_chart_version
}

resource "kubernetes_service_account" "reader" {
  metadata {
    name        = var.reader_service_account
    namespace   = "external-secrets"
    annotations = { "eks.amazonaws.com/role-arn" = aws_iam_role.reader.arn }
  }

  depends_on = [helm_release.external_secrets]
}

resource "helm_release" "apps" {
  name       = "capstone5-apps"
  namespace  = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.2"

  values = [yamlencode({
    applications = {
      external-secrets-config = {
        namespace = "argocd"
        project   = "default"
        source = {
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_repo_revision
          path           = var.gitops_repo_path
        }
        destination = { server = "https://kubernetes.default.svc" }
        syncPolicy  = { automated = { prune = true, selfHeal = true } }
      }
    }
  })]

  depends_on = [helm_release.external_secrets, kubernetes_service_account.reader]
}
