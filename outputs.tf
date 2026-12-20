output "url" {
  description = "Address of the load balancer"
  value       = "http://127.0.0.1:${var.lb_port}"
}

output "backends" {
  description = "Names of the web containers behind the load balancer"
  value       = docker_container.web[*].name
}
