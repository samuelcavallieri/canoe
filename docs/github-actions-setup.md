# GitHub Actions CI/CD Setup

This document explains how to set up and configure GitHub Actions for the Hello World API project.

## Repository Secrets

Configure the following secrets in your GitHub repository settings:

### Required Secrets

1. **AWS_ACCESS_KEY_ID**
   - AWS access key for deployment
   - Create an IAM user with necessary permissions

2. **AWS_SECRET_ACCESS_KEY**
   - AWS secret key for deployment
   - Store securely in GitHub secrets

3. **AWS_ACCOUNT_ID**
   - Your AWS account ID (12-digit number)
   - Used for ECR repository URLs

### Optional Secrets

4. **SLACK_WEBHOOK** (optional)
   - Slack webhook URL for notifications
   - Used for deployment notifications

## IAM Permissions

Create an IAM user with the following policy for GitHub Actions:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ecr:*",
                "ecs:*",
                "ec2:*",
                "iam:*",
                "logs:*",
                "kafka:*",
                "lambda:*",
                "application-autoscaling:*",
                "cloudwatch:*",
                "route53:*",
                "acm:*",
                "kms:*"
            ],
            "Resource": "*"
        }
    ]
}
```

## Environment Protection Rules

Set up environment protection rules in GitHub:

### Development Environment
- No protection rules required
- Auto-deploys from `develop` branch

### Staging Environment
- No protection rules required
- Auto-deploys from `main` branch

### Production Environment
- **Required reviewers**: Add team members who can approve production deployments
- **Wait timer**: 5 minutes (optional)
- **Deployment branches**: Only `main` branch

## Workflow Triggers

### Automatic Triggers
- **Push to `develop`**: Deploys to development
- **Push to `main`**: Deploys to staging, then production (with approval)
- **Pull Request**: Runs tests and security scans

### Manual Triggers
- **Terraform Plan Only**: Run terraform plan for any environment
- **Rollback**: Rollback any environment to previous version
- **Security Scan**: Run comprehensive security scans

## Branch Strategy

```
main (production)
├── develop (staging)
│   ├── feature/new-api-endpoint
│   ├── feature/improve-logging
│   └── bugfix/fix-kafka-connection
```

### Workflow
1. Create feature branch from `develop`
2. Make changes and create PR to `develop`
3. After review, merge to `develop` (auto-deploys to dev)
4. Create PR from `develop` to `main`
5. After review, merge to `main` (auto-deploys to staging, then prod with approval)

## Security Features

### Automated Security Scanning
- **Trivy**: Container vulnerability scanning
- **CodeQL**: Code analysis for security issues
- **Checkov**: Infrastructure security scanning
- **TFSec**: Terraform security scanning
- **TruffleHog**: Secret detection

### Security Alerts
- GitHub Security tab shows all security findings
- Automated PR comments for security issues
- Slack notifications for critical vulnerabilities

## Monitoring and Notifications

### Slack Integration
Configure Slack webhook for:
- Deployment success/failure notifications
- Security alerts
- Rollback notifications

### GitHub Notifications
- PR comments with Terraform plans
- Security scan results
- Deployment status updates

## Troubleshooting

### Common Issues

1. **ECR Login Failed**
   - Check AWS credentials
   - Verify ECR repository exists
   - Ensure IAM permissions include ECR access

2. **Terraform Plan Failed**
   - Check AWS credentials
   - Verify S3 backend configuration
   - Ensure all required variables are set

3. **ECS Deployment Failed**
   - Check ECR image exists
   - Verify ECS cluster and service exist
   - Check CloudWatch logs for errors

### Debug Steps

1. Check GitHub Actions logs
2. Verify AWS CloudWatch logs
3. Check ECS service events
4. Validate Terraform state

## Best Practices

1. **Always review Terraform plans** before applying
2. **Test in development** before promoting to staging
3. **Use feature flags** for gradual rollouts
4. **Monitor deployments** closely
5. **Keep secrets secure** and rotate regularly
6. **Use least privilege** IAM policies
7. **Enable audit logging** for compliance

## Cost Optimization

1. **Use spot instances** for non-critical workloads
2. **Set up auto-scaling** to handle traffic spikes
3. **Monitor resource usage** and optimize accordingly
4. **Use lifecycle policies** for ECR images
5. **Clean up unused resources** regularly
