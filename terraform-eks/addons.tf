module "eks_addons" {
  source  = "aws-ia/eks-blueprints-addons/aws"
  version = "~> 1.0"

  cluster_name      = module.eks.cluster_name
  cluster_endpoint  = module.eks.cluster_endpoint
  cluster_version   = module.eks.cluster_version
  oidc_provider_arn = module.eks.oidc_provider_arn

  enable_cert_manager = true
  cert_manager = {
    namespace = "cert-manager"
  }

  cert_manager_route53_hosted_zone_arns = []
  observability_tag                     = null

  depends_on = [module.eks]
}

resource "time_sleep" "wait_for_cluster_addons" {
  create_duration = "30s"
  depends_on      = [module.eks, module.eks_addons]
}

resource "kubectl_manifest" "alb_ingress_class_params" {
  yaml_body = yamlencode({
    apiVersion = "eks.amazonaws.com/v1"
    kind       = "IngressClassParams"
    metadata = {
      name = "alb"
    }
    spec = {
      scheme = "internet-facing"
    }
  })

  depends_on = [time_sleep.wait_for_cluster_addons]
}

resource "kubectl_manifest" "alb_ingress_class" {
  yaml_body = yamlencode({
    apiVersion = "networking.k8s.io/v1"
    kind       = "IngressClass"
    metadata = {
      name = "alb"
    }
    spec = {
      controller = "eks.amazonaws.com/alb"
      parameters = {
        apiGroup = "eks.amazonaws.com"
        kind     = "IngressClassParams"
        name     = kubectl_manifest.alb_ingress_class_params.name
      }
    }
  })

  depends_on = [kubectl_manifest.alb_ingress_class_params]
}