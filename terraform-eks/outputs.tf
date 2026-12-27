output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS control plane URL"
  value       = module.eks.cluster_endpoint
}

output "vpc_id" {
  description = "VPC ID created for EKS"
  value       = module.vpc.vpc_id
}

output "configure_kubectl" {
  description = "Command to connect kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}
