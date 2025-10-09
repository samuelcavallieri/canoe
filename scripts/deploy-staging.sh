#!/bin/bash

# Deploy to Staging Environment
set -e

echo "🚀 Deploying to Staging Environment..."

# Change to terraform directory
cd "$(dirname "$0")/../terraform"

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

# Select workspace (optional, for state isolation)
terraform workspace select staging || terraform workspace new staging

# Plan deployment
echo "📋 Planning deployment..."
terraform plan -var-file="environments/staging/terraform.tfvars" -out=staging.tfplan

# Apply deployment
echo "🏗️ Applying deployment..."
terraform apply staging.tfplan

# Get outputs
echo "📊 Deployment outputs:"
terraform output

echo "✅ Staging deployment completed!"
echo ""
echo "🔗 ALB DNS Name: $(terraform output -raw alb_dns_name)"
echo "📦 ECR Repository: $(terraform output -raw ecr_repository_url)"
echo "☁️ MSK Bootstrap Brokers: $(terraform output -raw msk_bootstrap_brokers)"
