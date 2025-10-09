#!/bin/bash

# Deploy to Development Environment
set -e

echo "🚀 Deploying to Development Environment..."

# Change to terraform directory
cd "$(dirname "$0")/../terraform"

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

# Select workspace (optional, for state isolation)
terraform workspace select dev || terraform workspace new dev

# Plan deployment
echo "📋 Planning deployment..."
terraform plan -var-file="environments/dev/terraform.tfvars" -out=dev.tfplan

# Apply deployment
echo "🏗️ Applying deployment..."
terraform apply dev.tfplan

# Get outputs
echo "📊 Deployment outputs:"
terraform output

echo "✅ Development deployment completed!"
echo ""
echo "🔗 ALB DNS Name: $(terraform output -raw alb_dns_name)"
echo "📦 ECR Repository: $(terraform output -raw ecr_repository_url)"
echo "☁️ MSK Bootstrap Brokers: $(terraform output -raw msk_bootstrap_brokers)"
