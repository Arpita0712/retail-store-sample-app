#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME=$(terraform output -raw cluster_name 2>/dev/null || echo "")
REGION=$(grep -E '^aws_region' terraform.tfvars | cut -d'"' -f2)

if [ -n "$CLUSTER_NAME" ] && [ -n "$REGION" ]; then
  echo "==> 1. Connecting to cluster $CLUSTER_NAME ($REGION)..."
  aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER_NAME" >/dev/null 2>&1 || true

  echo "==> 2. Removing Argo CD Applications, Ingresses, and LoadBalancer Services..."
  kubectl delete applications --all -n argocd --ignore-not-found || true
  kubectl delete ingress --all -A --ignore-not-found || true
  kubectl get svc -A -o jsonpath='{range .items[?(@.spec.type=="LoadBalancer")]}{.metadata.namespace}{" "}{.metadata.name}{"\n"}{end}' \

    | xargs -r -n2 kubectl delete svc -n || true

  echo "==> 3. Waiting 60s for AWS to finish deleting Load Balancers and ENIs..."
  sleep 60
fi

echo "==> 4. Destroying Terraform infrastructure..."
terraform destroy -auto-approve

echo "==> All resources destroyed cleanly!"