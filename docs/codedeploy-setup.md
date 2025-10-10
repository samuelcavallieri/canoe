# CodeDeploy Blue/Green Deployment Setup

This document explains the CodeDeploy Blue/Green deployment configuration for the Hello World API project.

## Overview

CodeDeploy provides Blue/Green deployments for ECS services, ensuring zero-downtime deployments with automatic rollback capabilities.

## Architecture

```
┌─────────────────┐    ┌─────────────────┐
│   Blue (Old)    │    │  Green (New)    │
│   ECS Tasks     │    │   ECS Tasks     │
└─────────────────┘    └─────────────────┘
         │                       │
         └───────────┬───────────┘
                     │
            ┌─────────────────┐
            │  Application    │
            │  Load Balancer  │
            └─────────────────┘
```

## Components

### 1. CodeDeploy Application
- **Name**: `hello-world-api-api`
- **Platform**: ECS
- **Purpose**: Manages Blue/Green deployments

### 2. Deployment Group
- **Name**: `hello-world-api-api-deployment-group`
- **Service**: ECS Fargate service
- **Load Balancer**: Application Load Balancer with target groups

### 3. AppSpec Configuration
- **File**: `appspec.yml`
- **Purpose**: Defines deployment configuration
- **Target**: ECS service with load balancer integration

## Deployment Process

### Blue/Green Deployment Flow

1. **Create Green Environment**
   - Deploy new task definition with updated image
   - Create new ECS tasks in green environment
   - Health check the new tasks

2. **Traffic Shift**
   - Gradually shift traffic from blue to green
   - Monitor application health during shift
   - Complete traffic shift to green

3. **Cleanup**
   - Terminate blue environment tasks
   - Clean up old resources

### Automatic Rollback

- **Deployment Failure**: Automatic rollback to blue environment
- **Health Check Failure**: Traffic shifted back to blue
- **Manual Rollback**: Available through AWS Console or CLI

## Configuration

### Environment Variables

```hcl
# Enable CodeDeploy in terraform.tfvars
codedeploy_enabled = true
```

### Deployment Settings

- **Deployment Ready Action**: `CONTINUE_DEPLOYMENT`
- **Wait Time**: 0 minutes (immediate)
- **Terminate Blue Instances**: `TERMINATE`
- **Termination Wait Time**: 5 minutes

## GitHub Actions Integration

### Automatic Deployment

CodeDeploy is automatically triggered after Terraform apply:

```yaml
- name: Deploy with CodeDeploy (if enabled)
  run: |
    if terraform output -raw codedeploy_app_name 2>/dev/null; then
      # Create deployment with new task definition
      aws deploy create-deployment ...
    fi
```

### Manual Deployment

Use the dedicated CodeDeploy workflow:

```bash
# Trigger manual deployment
gh workflow run codedeploy.yml -f environment=prod -f image_tag=v1.2.3
```

## Monitoring and Verification

### Deployment Status

```bash
# Check deployment status
aws deploy get-deployment --deployment-id <deployment-id>

# List deployment instances
aws deploy list-deployment-instances --deployment-id <deployment-id>
```

### Health Checks

- **ECS Health Checks**: Container health checks
- **ALB Health Checks**: Target group health checks
- **Application Health Checks**: Custom endpoint verification

### CloudWatch Metrics

- **Deployment Success Rate**
- **Deployment Duration**
- **Rollback Frequency**
- **Application Performance**

## Best Practices

### 1. Pre-deployment Testing
- Run integration tests before deployment
- Validate new image in staging environment
- Check application compatibility

### 2. Monitoring During Deployment
- Monitor CloudWatch metrics
- Watch application logs
- Check health check status

### 3. Rollback Strategy
- Set appropriate health check thresholds
- Configure automatic rollback triggers
- Test rollback procedures

### 4. Resource Management
- Clean up old task definitions
- Monitor ECS service limits
- Optimize resource allocation

## Troubleshooting

### Common Issues

1. **Deployment Stuck**
   ```bash
   # Check deployment status
   aws deploy get-deployment --deployment-id <deployment-id>
   
   # Check ECS service events
   aws ecs describe-services --cluster <cluster> --services <service>
   ```

2. **Health Check Failures**
   ```bash
   # Check target group health
   aws elbv2 describe-target-health --target-group-arn <arn>
   
   # Check container logs
   aws logs tail /ecs/hello-world-api-api --follow
   ```

3. **Rollback Issues**
   ```bash
   # Manual rollback
   aws deploy stop-deployment --deployment-id <deployment-id>
   
   # Check rollback status
   aws deploy get-deployment --deployment-id <deployment-id>
   ```

### Debug Steps

1. **Check IAM Permissions**
   - Verify CodeDeploy service role
   - Check ECS task execution role
   - Validate ALB permissions

2. **Validate Configuration**
   - Check AppSpec file format
   - Verify task definition
   - Confirm target group configuration

3. **Monitor Logs**
   - ECS service logs
   - CodeDeploy deployment logs
   - Application logs

## Security Considerations

### IAM Permissions

CodeDeploy requires minimal permissions:
- ECS service management
- ALB target group updates
- CloudWatch monitoring

### Network Security

- Tasks run in private subnets
- Security groups restrict access
- ALB provides SSL termination

### Secrets Management

- Environment variables for configuration
- ECR for secure image storage
- KMS for encryption at rest

## Cost Optimization

### Resource Efficiency

- Use Fargate Spot for non-critical workloads
- Right-size task definitions
- Implement auto-scaling

### Deployment Optimization

- Minimize deployment frequency
- Use efficient image layers
- Clean up old resources

## Advanced Features

### Custom Hooks

Add Lambda functions for custom deployment logic:

```yaml
Hooks:
  - BeforeInstall: "arn:aws:lambda:region:account:function:BeforeInstall"
  - AfterInstall: "arn:aws:lambda:region:account:function:AfterInstall"
  - ApplicationStart: "arn:aws:lambda:region:account:function:ApplicationStart"
  - ApplicationStop: "arn:aws:lambda:region:account:function:ApplicationStop"
```

### Traffic Shifting

Configure gradual traffic shifting:

```hcl
blue_green_deployment_config {
  deployment_ready_option {
    action_on_timeout = "CONTINUE_DEPLOYMENT"
    wait_time_in_minutes = 5
  }
}
```

### Multiple Target Groups

Support for multiple target groups:

```yaml
LoadBalancerInfo:
  TargetGroupInfoList:
    - Name: "api-tg"
      ContainerName: "api"
      ContainerPort: 3000
    - Name: "admin-tg"
      ContainerName: "admin"
      ContainerPort: 8080
```
