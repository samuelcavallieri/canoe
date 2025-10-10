terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

# Local values
locals {
  name = var.project_name
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
  availability_zones = length(var.availability_zones) > 0 ? var.availability_zones : data.aws_availability_zones.available.names
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  name                = local.name
  vpc_cidr           = var.vpc_cidr
  availability_zones = local.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags               = local.common_tags
}

# ECR Module
module "ecr" {
  source = "./modules/ecr"

  repository_name = "${local.name}-api"
  lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"]
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = {
          type = "expire"
        }
      },
      {
        rulePriority = 2
        description  = "Delete untagged images older than 1 day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
  tags = local.common_tags
}

# KMS Key for MSK encryption
resource "aws_kms_key" "msk" {
  description             = "KMS key for MSK cluster encryption"
  deletion_window_in_days = 7

  tags = local.common_tags
}

# KMS Key Alias
resource "aws_kms_alias" "msk" {
  name          = "alias/${local.name}-msk"
  target_key_id = aws_kms_key.msk.key_id
}

# MSK Module
module "msk" {
  source = "./modules/msk"

  name                        = local.name
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnet_ids
  kms_key_id                 = aws_kms_key.msk.arn
  instance_type              = var.msk_instance_type
  ebs_volume_size            = var.msk_storage_size
  topics                     = ["events"]
  allowed_security_group_ids = [] # Will be updated after ECS and Lambda are created
  tags                       = local.common_tags
}

# ALB Module
module "alb" {
  source = "./modules/alb"

  name            = local.name
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.public_subnet_ids
  certificate_arn = aws_acm_certificate.main.arn
  tags           = local.common_tags
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  name                     = local.name
  service_name            = "api"
  aws_region             = var.aws_region
  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.private_subnet_ids
  alb_security_group_ids = [module.alb.security_group_id]
  container_image        = "${module.ecr.repository_url}:latest"
  container_environment = [
    {
      name  = "PORT"
      value = "3000"
    },
    {
      name  = "KAFKA_BROKER"
      value = join(",", module.msk.bootstrap_brokers)
    }
  ]
  target_group_arn = module.alb.target_group_arn
  msk_cluster_arn  = module.msk.msk_cluster_arn
  desired_count    = var.ecs_desired_count
  task_cpu         = var.ecs_task_cpu
  task_memory      = var.ecs_task_memory
  log_retention_days = var.log_retention_days
  codedeploy_enabled = var.codedeploy_enabled
  tags             = local.common_tags
}

# CodeDeploy Module (only if enabled)
module "codedeploy" {
  count = var.codedeploy_enabled ? 1 : 0
  source = "./modules/codedeploy"

  name                = local.name
  service_name       = "api"
  ecs_cluster_name   = module.ecs.ecs_cluster_id
  ecs_service_name   = module.ecs.ecs_service_name
  target_group_name  = split("/", module.alb.target_group_arn)[1] # Extract name from ARN
  tags              = local.common_tags
}

# Lambda Module
module "lambda" {
  source = "./modules/lambda"

  name              = local.name
  function_name    = "kafka-consumer"
  filename         = "lambda-kafka-consumer.zip"
  handler          = "index.handler"
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  msk_cluster_arn  = module.msk.msk_cluster_arn
  msk_topics       = ["events"]
  environment_variables = {
    LOG_LEVEL = "INFO"
  }
  memory_size = var.lambda_memory_size
  timeout     = var.lambda_timeout
  log_retention_days = var.log_retention_days
  tags = local.common_tags
}

# Update MSK security group to allow ECS and Lambda access
resource "aws_security_group_rule" "msk_ecs_ingress" {
  type                     = "ingress"
  from_port                = 9092
  to_port                  = 9092
  protocol                 = "tcp"
  source_security_group_id = module.ecs.security_group_id
  security_group_id        = module.msk.security_group_id
}

resource "aws_security_group_rule" "msk_ecs_sasl_ingress" {
  type                     = "ingress"
  from_port                = 9096
  to_port                  = 9096
  protocol                 = "tcp"
  source_security_group_id = module.ecs.security_group_id
  security_group_id        = module.msk.security_group_id
}

resource "aws_security_group_rule" "msk_lambda_ingress" {
  type                     = "ingress"
  from_port                = 9092
  to_port                  = 9092
  protocol                 = "tcp"
  source_security_group_id = module.lambda.security_group_id
  security_group_id        = module.msk.security_group_id
}

resource "aws_security_group_rule" "msk_lambda_sasl_ingress" {
  type                     = "ingress"
  from_port                = 9096
  to_port                  = 9096
  protocol                 = "tcp"
  source_security_group_id = module.lambda.security_group_id
  security_group_id        = module.msk.security_group_id
}

# ACM Certificate
resource "aws_acm_certificate" "main" {
  domain_name       = "*.${local.name}.local"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}

# Route53 Hosted Zone (for local testing)
resource "aws_route53_zone" "main" {
  name = "${local.name}.local"

  tags = local.common_tags
}

# Route53 Record for certificate validation
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.main.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.main.zone_id
}

# ACM Certificate Validation
resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}
