output "gateway_hostname" {
  value = "kubectl get svc istio-ingressgateway -n istio-ingress -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'"
}

output "curl_example" {
  value = "curl -kI --resolve ${var.gateway_host}:443:<nlb-ip> https://${var.gateway_host}/"
}
