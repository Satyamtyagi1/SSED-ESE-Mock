output "app_url" {
  description = "TaskFlow application endpoint"
  value       = "http://localhost:${var.frontend_port}"
}

output "health_endpoint" {
  description = "TaskFlow backend health endpoint through Nginx"
  value       = "http://localhost:${var.frontend_port}/health"
}

output "network_name" {
  description = "Terraform-managed Docker network"
  value       = docker_network.taskflow.name
}

output "frontend_container" {
  description = "Terraform-managed frontend container"
  value       = docker_container.frontend.name
}
