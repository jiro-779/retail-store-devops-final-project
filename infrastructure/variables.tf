variable "image_tag" {
  description = "Docker image tag deployed to ECS"
  type        = string
  default     = "initial"
}

variable "desired_count" {
  description = "Number of tasks per microservice"
  type        = number
  default     = 1
}