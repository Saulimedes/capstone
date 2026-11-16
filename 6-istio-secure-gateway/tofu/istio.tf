locals {
  istio_repo = "https://istio-release.storage.googleapis.com/charts"
}

resource "helm_release" "base" {
  name             = "istio-base"
  namespace        = "istio-system"
  create_namespace = true
  repository       = local.istio_repo
  chart            = "base"
  version          = var.istio_version
}

resource "helm_release" "istiod" {
  name       = "istiod"
  namespace  = "istio-system"
  repository = local.istio_repo
  chart      = "istiod"
  version    = var.istio_version

  depends_on = [helm_release.base]
}

resource "kubernetes_namespace" "ingress" {
  metadata {
    name   = "istio-ingress"
    labels = { "istio-injection" = "enabled" }
  }
}

resource "helm_release" "gateway" {
  name       = "istio-ingressgateway"
  namespace  = kubernetes_namespace.ingress.metadata[0].name
  repository = local.istio_repo
  chart      = "gateway"
  version    = var.istio_version

  values = [yamlencode({
    service = {
      type = "LoadBalancer"
      annotations = {
        "service.beta.kubernetes.io/aws-load-balancer-type"            = "external"
        "service.beta.kubernetes.io/aws-load-balancer-nlb-target-type" = "ip"
        "service.beta.kubernetes.io/aws-load-balancer-scheme"          = "internet-facing"
      }
      loadBalancerSourceRanges = var.gateway_allowed_cidrs
      ports = [
        { name = "https", port = 443, targetPort = 443, protocol = "TCP" }
      ]
    }
    autoscaling = { enabled = false }
  })]

  depends_on = [helm_release.istiod]
}

resource "kubernetes_labels" "app_namespace" {
  api_version = "v1"
  kind        = "Namespace"
  metadata {
    name = var.app_namespace
  }
  labels = { "istio-injection" = "enabled" }
  force  = true
}

resource "helm_release" "apps" {
  name       = "capstone6-apps"
  namespace  = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.2"

  values = [yamlencode({
    applications = {
      istio-config = {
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

  depends_on = [helm_release.gateway]
}
