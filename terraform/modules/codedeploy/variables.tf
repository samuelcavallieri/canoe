variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "service_name" {
  description = "Name of the service"
  type        = string
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "target_group_name" {
  description = "Name of the target group"
  type        = string
}

variable "deployment_ready_action" {
  description = "Action to take when deployment is ready"
  type        = string
  default     = "CONTINUE_DEPLOYMENT"
  validation {
    condition     = contains(["CONTINUE_DEPLOYMENT", "STOP_DEPLOYMENT"], var.deployment_ready_action)
    error_message = "Deployment ready action must be either CONTINUE_DEPLOYMENT or STOP_DEPLOYMENT."
  }
}

variable "deployment_ready_wait_time" {
  description = "Wait time in minutes before deployment ready action"
  type        = number
  default     = 0
}

variable "terminate_blue_instances_action" {
  description = "Action to take when terminating blue instances"
  type        = string
  default     = "TERMINATE"
  validation {
    condition     = contains(["TERMINATE", "KEEP_ALIVE"], var.terminate_blue_instances_action)
    error_message = "Terminate blue instances action must be either TERMINATE or KEEP_ALIVE."
  }
}

variable "terminate_blue_instances_wait_time" {
  description = "Wait time in minutes before terminating blue instances"
  type        = number
  default     = 5
}

variable "create_agent_role" {
  description = "Whether to create IAM role for CodeDeploy agent"
  type        = bool
  default     = false
}

variable "artifact_bucket" {
  description = "S3 bucket for deployment artifacts"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
