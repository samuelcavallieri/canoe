variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where MSK will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for MSK brokers"
  type        = list(string)
}

variable "kafka_version" {
  description = "Kafka version"
  type        = string
  default     = "2.8.1"
}

variable "number_of_broker_nodes" {
  description = "Number of broker nodes"
  type        = number
  default     = 3
}

variable "instance_type" {
  description = "Instance type for MSK brokers"
  type        = string
  default     = "kafka.t3.small"
}

variable "ebs_volume_size" {
  description = "EBS volume size for MSK brokers (in GB)"
  type        = number
  default     = 100
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = null
}

variable "enable_iam_auth" {
  description = "Enable IAM authentication"
  type        = bool
  default     = true
}

variable "allowed_security_group_ids" {
  description = "List of security group IDs allowed to access MSK"
  type        = list(string)
  default     = []
}

variable "topics" {
  description = "List of topics to create"
  type        = list(string)
  default     = ["events"]
}

variable "topic_partitions" {
  description = "Number of partitions for topics"
  type        = number
  default     = 3
}

variable "topic_replication_factor" {
  description = "Replication factor for topics"
  type        = number
  default     = 3
}

variable "server_properties" {
  description = "Kafka server properties"
  type        = string
  default     = <<-EOT
    auto.create.topics.enable=true
    default.replication.factor=3
    min.insync.replicas=2
    num.partitions=3
  EOT
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
