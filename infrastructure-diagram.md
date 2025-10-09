# Infrastructure Diagram

This diagram shows the complete AWS infrastructure for the Hello World API service.

```mermaid
graph TB
    %% Internet and Users
    Internet[Internet] --> ALB[Application Load Balancer]
    
    %% Public Subnet
    subgraph PublicSubnet["Public Subnet"]
        ALB
        NAT[NAT Gateway]
    end
    
    %% Private Subnets
    subgraph PrivateSubnet1["Private Subnet 1"]
        ECS1[ECS Fargate Task 1]
    end
    
    subgraph PrivateSubnet2["Private Subnet 2"]
        ECS2[ECS Fargate Task 2]
    end
    
    subgraph PrivateSubnet3["Private Subnet 3"]
        MSK[MSK Cluster<br/>Kafka Brokers]
    end
    
    %% ECS Cluster
    subgraph ECSCluster["ECS Cluster"]
        ECS1
        ECS2
    end
    
    %% Lambda
    Lambda[Lambda Function<br/>Kafka Consumer]
    
    %% CloudWatch
    CloudWatch[CloudWatch Logs]
    
    %% ECR
    ECR[ECR Repository<br/>Docker Images]
    
    %% Connections
    ALB --> ECS1
    ALB --> ECS2
    ECS1 --> MSK
    ECS2 --> MSK
    MSK --> Lambda
    ECS1 --> CloudWatch
    ECS2 --> CloudWatch
    Lambda --> CloudWatch
    ECS1 --> ECR
    ECS2 --> ECR
    
    %% VPC
    subgraph VPC["VPC (10.0.0.0/16)"]
        PublicSubnet
        PrivateSubnet1
        PrivateSubnet2
        PrivateSubnet3
        ECSCluster
        Lambda
    end
    
    %% Styling
    classDef public fill:#e1f5fe
    classDef private fill:#f3e5f5
    classDef compute fill:#e8f5e8
    classDef storage fill:#fff3e0
    classDef network fill:#fce4ec
    
    class PublicSubnet,ALB,NAT public
    class PrivateSubnet1,PrivateSubnet2,PrivateSubnet3 private
    class ECS1,ECS2,Lambda compute
    class MSK,ECR,CloudWatch storage
    class VPC network
```

## Architecture Components

### Network Layer
- **VPC**: Custom Virtual Private Cloud with CIDR 10.0.0.0/16
- **Public Subnets**: 3 subnets for load balancer and NAT gateways
- **Private Subnets**: 3 subnets for ECS tasks and MSK cluster
- **Internet Gateway**: Provides internet access to public subnets
- **NAT Gateways**: Provides outbound internet access for private subnets

### Compute Layer
- **ECS Cluster**: Fargate-based container orchestration
- **ECS Service**: Runs 2 instances of the Hello World API
- **Application Load Balancer**: Distributes traffic and handles SSL termination
- **Lambda Function**: Consumes messages from Kafka topic

### Data Layer
- **MSK Cluster**: Managed Kafka service with 3 brokers
- **ECR Repository**: Stores Docker images for the API service
- **CloudWatch Logs**: Centralized logging for all services

### Security
- **Security Groups**: Network-level firewall rules
- **IAM Roles**: Service-specific permissions
- **KMS**: Encryption for MSK cluster
- **ACM Certificate**: SSL/TLS certificate for HTTPS

### API Endpoints
- `GET /hello` - Returns "Hello World!" message
- `GET /current_time?name=some_name` - Returns timestamp and publishes to Kafka
- `GET /healthcheck` - Health check endpoint for load balancer
