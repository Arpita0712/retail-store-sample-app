resource "aws_ecr_repository" "services" {
  for_each = toset(["catalog", "ui", "cart", "orders", "checkout"])

  name                 = "${var.project_name}/${each.key}"
  image_tag_mutability = "MUTABLE"
  force_delete         = true # Ensures ./down.sh never gets blocked by images!

  image_scanning_configuration {
    scan_on_push = true
  }
}

output "ecr_repository_urls" {
  value = { for k, v in aws_ecr_repository.services : k => v.repository_url }
}
