variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
}

variable "filename" {
  description = "Path to the function's deployment package"
  type        = string
}

variable "handler" {
  description = "Function entrypoint"
  type        = string
}

variable "runtime" {
  description = "Runtime for the Lambda function"
  type        = string
  default     = "nodejs18.x"
}

variable "timeout" {
  description = "Function timeout in seconds"
  type        = number
  default     = 60
}

variable "memory_size" {
  description = "Function memory size in MB"
  type        = number
  default     = 256
}

variable "description" {
  description = "Description of the Lambda function"
  type        = string
  default     = ""
}

variable "environment_variables" {
  description = "Environment variables for the Lambda function"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "VPC ID where Lambda will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for Lambda VPC configuration"
  type        = list(string)
  default     = []
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "msk_cluster_arn" {
  description = "MSK cluster ARN for event source mapping"
  type        = string
  default     = null
}

variable "msk_topics" {
  description = "List of MSK topics to consume from"
  type        = list(string)
  default     = ["events"]
}

variable "msk_starting_position" {
  description = "Starting position for MSK event source mapping"
  type        = string
  default     = "LATEST"
}

variable "msk_batch_size" {
  description = "Batch size for MSK event source mapping"
  type        = number
  default     = 10
}

variable "msk_maximum_batching_window" {
  description = "Maximum batching window for MSK event source mapping"
  type        = number
  default     = 5
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
