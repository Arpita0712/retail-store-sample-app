#!/usr/bin/env bash
set -euo pipefail

echo "==> 1. Initializing Terraform..."
terraform init

echo "==> 2. Creating VPC and EKS cluster..."
terraform apply -target=module.vpc -target=module.eks -auto-approve

echo "==> 3. Installing cert-manager, ALB IngressClass, and Argo CD..."
terraform apply -auto-approve

echo "==> 4. Updating kubeconfig..."
eval "$(terraform output -raw configure_kubectl)"

echo "==> Done! Cluster is ready:"
kubectl cluster-info

