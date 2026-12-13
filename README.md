# Retail Store — DevOps Final Project

## Project Overview

This project demonstrates the deployment and automation of a cloud-native microservices application on AWS using modern DevOps practices.

The application is based on the AWS Retail Store Sample App and uses custom Terraform infrastructure, containerized microservices, automated CI/CD pipelines, IAM security controls, and monitoring.

**Author:** Jirayr Hovsepyan  
**Program:** Armenia Code Academy — DevOps  
**AWS Region:** eu-north-1 (Stockholm)

## Architecture

The application uses Amazon ECS with AWS Fargate to run five containerized microservices inside private subnets.

An Application Load Balancer provides public access to the UI service, while AWS Cloud Map enables internal service discovery.

```mermaid
flowchart TD
    User[Users] --> ALB[Application Load Balancer]
    ALB --> UI[UI Service]

    subgraph ECS["Amazon ECS Fargate"]
        UI --> Catalog[Catalog Service]
        UI --> Cart[Cart Service]
        UI --> Checkout[Checkout Service]
        UI --> Orders[Orders Service]
        Checkout --> Orders
    end

    Catalog --> MariaDB[Amazon RDS MariaDB]
    Cart --> DynamoDB[Amazon DynamoDB]
    Checkout --> Redis[Amazon ElastiCache Redis]
    Orders --> PostgreSQL[Amazon RDS PostgreSQL]
    Orders --> MQ[Amazon MQ RabbitMQ]

    ECS --> CW[Amazon CloudWatch]
    CW --> SNS[Amazon SNS]
    SNS --> Email[Email Notifications]
```

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud Provider | Amazon Web Services |
| Infrastructure as Code | Terraform |
| Containerization | Docker |
| Container Orchestration | Amazon ECS Fargate |
| Container Registry | Amazon ECR |
| CI/CD | GitHub Actions |
| Networking | VPC, Subnets, NAT Gateway, ALB |
| Databases | RDS MariaDB, RDS PostgreSQL, DynamoDB |
| Caching | Amazon ElastiCache Redis |
| Messaging | Amazon MQ RabbitMQ |
| Service Discovery | AWS Cloud Map |
| Security | IAM, OIDC, Secrets Manager |
| Monitoring | CloudWatch, SNS |
| DNS and Certificates | Route 53, ACM |

## Microservices

| Service | Responsibility | Dependency |
|---|---|---|
| UI | Customer-facing web interface | Internal microservices |
| Catalog | Product catalog management | RDS MariaDB |
| Cart | Shopping cart management | DynamoDB |
| Checkout | Checkout workflow | ElastiCache Redis |
| Orders | Order processing | RDS PostgreSQL, RabbitMQ |

## AWS Infrastructure

The infrastructure is defined using Terraform and includes:

- A custom VPC across two Availability Zones.
- Two public subnets.
- Two private application subnets.
- Two private database subnets.
- Internet Gateway and NAT Gateway.
- Application Load Balancer.
- Five ECS Fargate services.
- Five ECR repositories.
- Managed databases, caching, and messaging services.
- Security groups and IAM roles.
- AWS Cloud Map private DNS namespace.
- CloudWatch log groups and alarm definitions.
- SNS topic and email subscription.

## Repository Structure

```text
retail-store-devops-final-project/
├── .github/
│   └── workflows/
│       └── retail-ci.yml
├── bootstrap/
│   ├── oidc.tf
│   ├── ci-policy.tf
│   ├── cd-role.tf
│   ├── cd-policy.tf
│   └── cd-policy.json
├── infrastructure/
│   ├── backend.tf
│   ├── provider.tf
│   ├── vpc.tf
│   ├── subnets.tf
│   ├── routing.tf
│   ├── nat.tf
│   ├── security-groups.tf
│   ├── alb.tf
│   ├── ecr.tf
│   ├── ecs-cluster.tf
│   ├── ecs-services.tf
│   ├── ecs-task-definitions.tf
│   ├── ecs-config.tf
│   ├── iam.tf
│   ├── rds.tf
│   ├── dynamodb.tf
│   ├── redis.tf
│   ├── rabbitmq.tf
│   ├── service.discovery.tf
│   ├── monitoring.tf
│   ├── sns.tf
│   ├── route53.tf
│   ├── acm.tf
│   ├── variables.tf
│   └── outputs.tf
├── src/
├── docs/
└── README.md
```

The `bootstrap/` directory manages GitHub Actions authentication and deployment permissions.

The `infrastructure/` directory contains the custom AWS infrastructure implementation.

## CI/CD Pipeline

GitHub Actions automates container image builds and application deployments.

```mermaid
flowchart TD
    Developer[Developer] --> Git[Push to main]
    Git --> CI[GitHub Actions CI]
    CI --> OIDC[AWS OIDC Authentication]
    OIDC --> Build[Build Five Docker Images]
    Build --> ECR[Push Images to Amazon ECR]
    ECR --> CD{Deployment Enabled?}
    CD -->|Yes| Plan[Terraform Plan]
    CD -->|No| Skip[Skip Deployment]
    Plan --> Validate[Validate Deployment Plan]
    Validate --> Apply[Terraform Apply]
    Apply --> ECS[Update ECS Services]
    ECS --> Verify[Verify Service Stability and Image Tags]
```

### Continuous Integration

- Triggered by pushes to the main branch or manual execution.
- Authenticates to AWS using OIDC.
- Builds Docker images using a matrix strategy.
- Tags images with the Git commit SHA.
- Pushes images to Amazon ECR.
- Uses immutable image tags.

### Continuous Deployment

- Runs after successful image builds when deployment is enabled.
- Uses a separate IAM deployment role.
- Generates and validates a Terraform deployment plan.
- Restricts automated infrastructure changes.
- Updates ECS task definitions and services.
- Waits for ECS service stability.
- Verifies deployed container image tags.

The `DEPLOY_ENABLED` repository variable controls whether automated deployment is executed.

## Security

The project applies security controls including:

- GitHub Actions OIDC authentication without permanent AWS access keys.
- Separate CI and CD IAM roles.
- Least-privilege IAM policies.
- ECS task roles and execution roles.
- Private application and database subnets.
- Security group-based network access.
- AWS Secrets Manager for sensitive application credentials.
- TLS connections for the catalog database.
- GitHub Secrets for sensitive workflow configuration.
- Production environment restricted to the main branch.

## Terraform State Management

Application infrastructure uses an Amazon S3 remote backend with state encryption and state locking.

Terraform state files, sensitive variable files, and generated plan files are excluded from version control.

## Monitoring and Notifications

Amazon CloudWatch collects application logs and ECS metrics.

The Terraform configuration defines ten metric alarms:

- Five CPU utilization alarms.
- Five memory utilization alarms.

Each alarm uses an 80% threshold and a five-minute evaluation period.

Amazon SNS is configured to deliver email notifications when alarms change state.

The SNS email subscription has been confirmed. All ten CloudWatch alarms have been deployed. End-to-end SNS email notification delivery was successfully tested using a simulated alarm state change.

## Deployment Guide

### Prerequisites

- AWS account and appropriate IAM permissions.
- AWS CLI.
- Terraform.
- Docker.
- Git and GitHub account.
- Configured Terraform backend.
- GitHub OIDC roles and repository configuration.

### Infrastructure Deployment

Initialize and validate the Terraform configuration:

```bash
terraform -chdir=infrastructure init
terraform -chdir=infrastructure validate
```

Before deploying the full infrastructure, ensure that the five ECR repositories contain images with the selected Git commit SHA.

Provide the monitoring email through the `TF_VAR_monitoring_email` environment variable.

Generate a deployment plan:

```bash
terraform -chdir=infrastructure plan \
  -var="image_tag=<existing-image-tag>" \
  -out=deploy.tfplan
```

Review the plan before applying it:

```bash
terraform -chdir=infrastructure apply deploy.tfplan
```

Enable automated deployments only after the initial infrastructure deployment is successful.

## Cost Management

To reduce AWS costs during development, expensive resources are removed when they are not required.

These include:

- NAT Gateway.
- Application Load Balancer.
- ECS Fargate services.
- RDS database instances.
- Amazon MQ broker.
- ElastiCache cluster.

Persistent resources such as ECR repositories, Terraform state storage, and selected networking resources are retained for future deployments.

Retained resources may still incur AWS charges.

## Project Status

| Component | Status |
|---|---|
| Local Docker deployment | Tested |
| AWS infrastructure deployment | Tested |
| ECS microservices | Tested |
| Application order workflow | Tested |
| Automated CI pipeline | Tested |
| Automated CD pipeline | Successfully tested |
| IAM security improvements | Configured |
| CloudWatch logging | Tested |
| SNS email subscription | Confirmed |
| CloudWatch alarms | All 10 deployed and verified |
| DNS and HTTPS | Successfully tested - HTTP 301 and HTTPS 200 |
| Final integration testing | Completed successfully |

## Application Screenshots & Deployment Verification

The application was successfully deployed to AWS and tested through a complete end-to-end shopping workflow.

### Application Homepage

Retail Store running on AWS ECS Fargate, accessible through a custom domain with HTTPS.

![Application Homepage](docs/screenshots/homepage.png)

### Product Details

Product information retrieved through the Catalog microservice.

![Product Details](docs/screenshots/product-details.png)

### Shopping Cart

Shopping cart functionality backed by Amazon DynamoDB.

![Shopping Cart](docs/screenshots/shopping-cart.png)

### Checkout Process

| Shipping Information | Payment Information |
| --- | --- |
| ![Address](docs/screenshots/checkout-address.png) | ![Payment](docs/screenshots/checkout-payment.png) |

### Successful Order Confirmation

End-to-end demonstration order completed successfully.

![Order Confirmation](docs/screenshots/order-confirmation.png)

### Amazon ECS Deployment

All five microservices running on AWS Fargate with zero pending tasks.

![ECS Services](docs/screenshots/ecs-services.png)

### CI/CD Pipeline

Successful automated build, image push to Amazon ECR, and deployment to Amazon ECS.

![CI/CD Pipeline](docs/screenshots/cicd-pipeline.png)

[View successful CI/CD workflow](https://github.com/jiro-779/retail-store-devops-final-project/actions/runs/48613513072)

### CloudWatch Monitoring

All ten CPU and memory alarms configured and in OK state during verification.

![CloudWatch Alarms](docs/screenshots/cloudwatch-alarms.png)

> Screenshots were captured during successful deployment and testing. AWS resources may be stopped or removed afterward to minimize costs.

---

## Acknowledgements

The application source code is based on the original [AWS Retail Store Sample App](https://github.com/aws-containers/retail-store-sample-app).

The custom Terraform infrastructure, CI/CD workflows, security configuration, and monitoring configuration were developed as part of the Armenia Code Academy DevOps final project.

The original project documentation is available in [docs/UPSTREAM-README.md](docs/UPSTREAM-README.md).

## License

See the [LICENSE](LICENSE) file for licensing information.