# Hello World API Service

A complete microservices architecture with a Hello World API service deployed on AWS ECS Fargate, integrated with Apache Kafka (MSK) and AWS Lambda for event processing.

## Application Overview

This application consists of:

1. **Hello World API Service**: A Node.js/Express microservice with three endpoints
2. **Kafka Integration**: Publishes events to MSK cluster
3. **Lambda Consumer**: Processes Kafka messages and logs to CloudWatch
4. **Infrastructure**: Complete AWS infrastructure managed with Terraform

### API Endpoints

- `GET /hello` - Returns a simple "Hello World!" message
- `GET /current_time?name=some_name` - Returns current timestamp and publishes to Kafka
- `GET /healthcheck` - Health check endpoint for load balancer

## Prerequisites

- Docker
- Node.js 18+
- AWS CLI configured
- Terraform
- kubectl (for local testing)

## Building the Docker Image

### 1. Build the image locally

```bash
# Build the Docker image
docker build -t hello-world-api .

# Verify the image was created
docker images | grep hello-world-api
```

### 2. Test the image locally

```bash
# Run the container locally
docker run -p 3000:3000 \
  -e KAFKA_BROKER=localhost:9092 \
  hello-world-api

# Test the endpoints
curl http://localhost:3000/hello
curl http://localhost:3000/current_time?name=John
curl http://localhost:3000/healthcheck
```

## Running the Image Locally

### Option 1: Docker Run

```bash
# Run with environment variables
docker run -d \
  --name hello-world-api \
  -p 3000:3000 \
  -e PORT=3000 \
  -e KAFKA_BROKER=localhost:9092 \
  hello-world-api
```

### Option 2: Docker Compose (with local Kafka)

Create a `docker-compose.yml` file:

```yaml
version: '3.8'
services:
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
      ZOOKEEPER_TICK_TIME: 2000

  kafka:
    image: confluentinc/cp-kafka:latest
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

  hello-world-api:
    build: .
    ports:
      - "3000:3000"
    environment:
      - PORT=3000
      - KAFKA_BROKER=kafka:9092
    depends_on:
      - kafka
```

Run with:
```bash
docker-compose up --build
```

## Tagging and Pushing to ECR

### 1. Get ECR login token

```bash
# Get the ECR repository URL from Terraform outputs
aws ecr get-login-password --region us-west-2 | docker login --username AWS --password-stdin <ECR_REPOSITORY_URL>
```

### 2. Tag the image

```bash
# Tag the image for ECR
docker tag hello-world-api:latest <ECR_REPOSITORY_URL>:latest
docker tag hello-world-api:latest <ECR_REPOSITORY_URL>:v1.0.0
```

### 3. Push to ECR

```bash
# Push the image
docker push <ECR_REPOSITORY_URL>:latest
docker push <ECR_REPOSITORY_URL>:v1.0.0
```

## Deploying Infrastructure with Terraform

### Option 1: GitHub Actions (Recommended)

The project includes comprehensive GitHub Actions workflows for CI/CD:

- **Automatic deployments** on push to `develop` (dev) and `main` (staging → prod)
- **Security scanning** with Trivy, CodeQL, Checkov, and TFSec
- **Manual workflows** for rollback, terraform plan, and cleanup
- **Environment protection** with approval gates for production

See [GitHub Actions Setup Guide](docs/github-actions-setup.md) for detailed configuration.

### Option 2: Manual Deployment

#### 1. Initialize Terraform

```bash
cd terraform
terraform init
```

#### 2. Plan the deployment

```bash
# For development
terraform plan -var-file="environments/dev/terraform.tfvars"

# For staging
terraform plan -var-file="environments/staging/terraform.tfvars"

# For production
terraform plan -var-file="environments/prod/terraform.tfvars"
```

#### 3. Deploy the infrastructure

```bash
# For development
terraform apply -var-file="environments/dev/terraform.tfvars"

# For staging
terraform apply -var-file="environments/staging/terraform.tfvars"

# For production
terraform apply -var-file="environments/prod/terraform.tfvars"
```

#### 4. Get outputs

```bash
# Get the ALB DNS name
terraform output alb_dns_name

# Get ECR repository URL
terraform output ecr_repository_url

# Get MSK bootstrap brokers
terraform output msk_bootstrap_brokers
```

## Invoking Lambda Function Locally

### 1. Install AWS SAM CLI

```bash
# macOS
brew install aws-sam-cli

# Or download from AWS
```

### 2. Create test event

Create `test-event.json`:

```json
{
  "eventId": "test-event-123",
  "records": {
    "events-0": [
      {
        "topic": "events",
        "partition": 0,
        "offset": 0,
        "timestamp": 1700000000000,
        "value": "eyJ0aW1lc3RhbXAiOjE3MDAwMDAwMDAsIm1lc3NhZ2UiOiJIZWxsbyBKb2huIiwicmVxdWVzdElkIjoiMTIzNDU2In0="
      }
    ]
  }
}
```

### 3. Invoke locally

```bash
# Navigate to lambda directory
cd lambda/kafka-consumer

# Install dependencies
npm install

# Create deployment package
zip -r lambda-kafka-consumer.zip .

# Invoke locally (requires AWS credentials)
aws lambda invoke \
  --function-name hello-world-api-kafka-consumer \
  --payload file://../test-event.json \
  --cli-binary-format raw-in-base64-out \
  response.json

# View response
cat response.json
```

### 4. Alternative: Use AWS SAM

Create `template.yaml`:

```yaml
AWSTemplateFormatVersion: '2010-09-09'
Transform: AWS::Serverless-2016-10-31

Resources:
  KafkaConsumerFunction:
    Type: AWS::Serverless::Function
    Properties:
      CodeUri: ./
      Handler: index.handler
      Runtime: nodejs18.x
      Events:
        KafkaEvent:
          Type: MSK
          Properties:
            Stream: !Ref MSKCluster
            Topic: events
            StartingPosition: LATEST
```

Run locally:
```bash
sam local invoke KafkaConsumerFunction --event ../test-event.json
```

## Testing the Complete System

### 1. Test API endpoints

```bash
# Get ALB DNS name
ALB_DNS=$(terraform output -raw alb_dns_name)

# Test endpoints
curl https://$ALB_DNS/hello
curl "https://$ALB_DNS/current_time?name=TestUser"
curl https://$ALB_DNS/healthcheck
```

### 2. Monitor CloudWatch Logs

```bash
# View ECS service logs
aws logs tail /ecs/hello-world-api-api --follow

# View Lambda logs
aws logs tail /aws/lambda/hello-world-api-kafka-consumer --follow
```

### 3. Verify Kafka messages

The `/current_time` endpoint publishes messages to the "events" topic, which are consumed by the Lambda function and logged to CloudWatch.

## Cleanup

### 1. Destroy Terraform infrastructure

```bash
cd terraform
terraform destroy
```

### 2. Remove local Docker images

```bash
docker rmi hello-world-api:latest
docker system prune -f
```

## Architecture Features

### Security
- ✅ Non-root user in Docker container
- ✅ Multi-stage Docker build (no build dependencies in final image)
- ✅ Security groups with least privilege access
- ✅ IAM roles with minimal permissions
- ✅ KMS encryption for MSK cluster
- ✅ HTTPS with SSL certificate

### Scalability
- ✅ ECS Fargate for serverless containers
- ✅ Application Load Balancer for traffic distribution
- ✅ Auto-scaling capabilities (can be configured)
- ✅ Multi-AZ deployment

### Observability
- ✅ Structured JSON logging with Winston
- ✅ CloudWatch integration
- ✅ Health checks
- ✅ Request tracing with unique IDs

### Best Practices
- ✅ Infrastructure as Code with Terraform
- ✅ Container best practices
- ✅ Event-driven architecture
- ✅ Separation of concerns
- ✅ Environment-based configuration

## Troubleshooting

### Common Issues

1. **ECS tasks failing to start**
   - Check CloudWatch logs
   - Verify ECR image exists and is accessible
   - Check security group configurations

2. **Lambda not receiving Kafka messages**
   - Verify MSK cluster is running
   - Check Lambda event source mapping
   - Verify security group allows Lambda to connect to MSK

3. **ALB health checks failing**
   - Check ECS service is running
   - Verify health check endpoint responds
   - Check security group allows ALB to reach ECS tasks

### Useful Commands

```bash
# Check ECS service status
aws ecs describe-services --cluster hello-world-api-cluster --services hello-world-api-api-service

# Check Lambda function status
aws lambda get-function --function-name hello-world-api-kafka-consumer

# Check MSK cluster status
aws kafka describe-cluster --cluster-arn <MSK_CLUSTER_ARN>

# View recent CloudWatch logs
aws logs describe-log-streams --log-group-name /ecs/hello-world-api-api --order-by LastEventTime --descending
```
