# Terraform Modules

This directory contains reusable Terraform modules for the Hello World API infrastructure.

## Module Structure

### VPC Module (`./vpc/`)
Creates a complete VPC with public and private subnets, NAT gateways, and routing.

**Features:**
- Custom VPC with configurable CIDR
- Public subnets with Internet Gateway
- Private subnets with NAT Gateways
- Route tables and associations
- Configurable availability zones

### ECS Module (`./ecs/`)
Creates ECS cluster, service, and task definition for containerized applications.

**Features:**
- ECS Fargate cluster with capacity providers
- Task definition with configurable resources
- Service with load balancer integration
- CloudWatch logging
- IAM roles and policies
- MSK integration support

### ALB Module (`./alb/`)
Creates Application Load Balancer with target groups and listeners.

**Features:**
- Application Load Balancer
- Target group with health checks
- HTTP to HTTPS redirect
- SSL certificate support
- Configurable security groups

### MSK Module (`./msk/`)
Creates Amazon MSK (Managed Streaming for Apache Kafka) cluster.

**Features:**
- MSK cluster with configurable brokers
- KMS encryption support
- IAM authentication
- Topic creation
- Security group configuration

### Lambda Module (`./lambda/`)
Creates Lambda function with MSK event source mapping.

**Features:**
- Lambda function with VPC configuration
- MSK event source mapping
- CloudWatch logging
- IAM roles and policies
- Configurable runtime and resources

### ECR Module (`./ecr/`)
Creates Elastic Container Registry repository.

**Features:**
- ECR repository with configurable settings
- Lifecycle policies
- Image scanning
- KMS encryption support
- Repository policies

## Usage

Each module can be used independently or combined as shown in the main configuration:

```hcl
module "vpc" {
  source = "./modules/vpc"
  
  name                = "my-app"
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b", "us-west-2c"]
  tags               = { Environment = "dev" }
}
```

## Environment-Specific Configurations

The modules support environment-specific configurations through variables:

- **Development**: Small instances, minimal resources
- **Staging**: Medium instances, moderate resources  
- **Production**: Large instances, high availability

## Best Practices

1. **Versioning**: Pin module versions in production
2. **State Management**: Use separate state files per environment
3. **Variables**: Use `.tfvars` files for environment-specific values
4. **Tags**: Apply consistent tagging across all resources
5. **Security**: Follow least privilege principle for IAM roles
6. **Monitoring**: Enable CloudWatch logging and monitoring

## Module Dependencies

```
VPC
├── ECS (depends on VPC)
├── ALB (depends on VPC)
├── MSK (depends on VPC)
└── Lambda (depends on VPC)

ECR (independent)
```

## Customization

Each module is designed to be configurable through variables. Common customizations include:

- Resource sizing (CPU, memory, storage)
- Security group rules
- IAM policies
- Log retention periods
- Instance types
- Scaling parameters

## Testing

Before deploying to production:

1. Test modules in development environment
2. Validate configurations with `terraform plan`
3. Review security group rules
4. Check IAM permissions
5. Verify resource limits and quotas
