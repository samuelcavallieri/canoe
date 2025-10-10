# Production Environment Configuration
aws_region = "us-west-2"
project_name = "hello-world-api"
environment = "prod"

# VPC Configuration
vpc_cidr = "10.2.0.0/16"
public_subnet_cidrs = ["10.2.101.0/24", "10.2.102.0/24", "10.2.103.0/24"]
private_subnet_cidrs = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]

# MSK Configuration
msk_instance_type = "kafka.m5.xlarge"
msk_storage_size = 500

# ECS Configuration
ecs_desired_count = 3
ecs_task_cpu = 1024
ecs_task_memory = 2048

# Lambda Configuration
lambda_memory_size = 1024
lambda_timeout = 300

# Logging
log_retention_days = 30

# CodeDeploy
codedeploy_enabled = true
