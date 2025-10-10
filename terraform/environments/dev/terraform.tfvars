# Development Environment Configuration
aws_region = "us-west-2"
project_name = "hello-world-api"
environment = "dev"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]

# MSK Configuration
msk_instance_type = "kafka.t3.small"
msk_storage_size = 100

# ECS Configuration
ecs_desired_count = 1
ecs_task_cpu = 256
ecs_task_memory = 512

# Lambda Configuration
lambda_memory_size = 256
lambda_timeout = 60

# Logging
log_retention_days = 7

# CodeDeploy
codedeploy_enabled = true
