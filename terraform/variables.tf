variable "frontend_port" {
  description = "Host port for the TaskFlow frontend"
  type        = number
  default     = 8091
}

variable "environment" {
  description = "Deployment environment label"
  type        = string
  default     = "production"
}
