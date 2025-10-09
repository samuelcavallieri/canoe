#!/bin/bash

# Deploy to Production Environment
set -e

echo "🚀 Deploying to Production Environment..."

# Change to terraform directory
cd "$(dirname "$0")/../terraform"

# Initialize Terraform
echo "📦 Initializing Terraform..."
terraform init

# Select workspace (optional, for state isolation)
terraform workspace select prod || terraform workspace new prod

# Plan deployment
echo "📋 Planning deployment..."
terraform plan -var-file="environments/prod/terraform.tfvars" -out=prod.tfplan

# Confirm deployment
echo "⚠️  PRODUCTION DEPLOYMENT - Please review the plan above"
read -p "Do you want to proceed with production deployment? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "❌ Production deployment cancelled"
    exit 1
fi

# Apply deployment
echo "🏗️ Applying deployment..."
terraform apply prod.tfplan

# Get outputs
echo "📊 Deployment outputs:"
terraform output

echo "✅ Production deployment completed!"
echo ""
echo "🔗 ALB DNS Name: $(terraform output -raw alb_dns_name)"
echo "📦 ECR Repository: $(terraform output -raw ecr_repository_url)"
echo "☁️ MSK Bootstrap Brokers: $(terraform output -raw msk_bootstrap_brokers)"
