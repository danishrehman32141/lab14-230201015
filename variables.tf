variable "prefix" {
  description = "Prefix for every name: s + your roll number"
  type        = string
  default     = "lab14"
}

variable "replicas" {
  description = "Number of web containers behind the load balancer"
  type        = number
  default     = 2

  validation {
    condition     = var.replicas >= 1 && var.replicas <= 5
    error_message = "replicas must be between 1 and 5."
  }
}

variable "lb_port" {
  description = "Host port of the lb: 8000 + last two digits of roll no."
  type        = number
  default     = 8080

  validation {
    condition     = var.lb_port >= 1024 && var.lb_port <= 65535
    error_message = "lb_port must be between 1024 and 65535."
  }
}

variable "image" {
  description = "Image for web and lb containers (always a pinned tag)"
  type        = string
  default     = "nginx:1.27-alpine"
}

variable "app_token" {
  description = "App token. Set TF_VAR_app_token; never put it in a file."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.app_token) >= 8
    error_message = "app_token must be at least 8 characters. Set TF_VAR_app_token."
  }
}
