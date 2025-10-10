# Staging Environment Configuration
aws_region = "us-west-2"
project_name = "hello-world-api"
environment = "staging"

# VPC Configuration
vpc_cidr = "10.1.0.0/16"
public_subnet_cidrs = ["10.1.101.0/24", "10.1.102.0/24", "10.1.103.0/24"]
private_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]

# MSK Configuration
msk_instance_type = "kafka.m5.large"
msk_storage_size = 200

# ECS Configuration
ecs_desired_count = 2
ecs_task_cpu = 512
ecs_task_memory = 1024

# Lambda Configuration
lambda_memory_size = 512
lambda_timeout = 120

# Logging
log_retention_days = 14

# CodeDeploy
codedeploy_enabled = true
