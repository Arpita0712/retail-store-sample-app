variable "project_name" {
  description = "Unique project name used for the EKS cluster and AWS resources"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([-a-z0-9]{0,38}[a-z0-9])?$", var.project_name))
    error_message = "Use 1 to 40 lowercase letters, digits or hyphens; start and end with a letter or digit."
  }
}

variable "aws_region" {
  description = "AWS region for the EKS cluster"
  type        = string
}

variable "my_ip" {
  description = "Public IPv4 address allowed to access the public EKS API endpoint"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.my_ip)) && endswith(var.my_ip, "/32")
    error_message = "Provide a single public IPv4 address in CIDR notation, ending in /32."
  }
}

variable "cluster_version" {
  description = "Kubernetes version for EKS"
  type        = string
  default     = "1.32"
}

variable "argocd_namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "5.51.6"
}

variable "github_repo" {
  description = "GitHub repository in owner/repo format"
  type        = string
}