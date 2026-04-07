🚀 Formbricks Enterprise Infrastructure

A robust, multi-tier deployment of the Formbricks survey engine on AWS, managed entirely via Terraform. This project demonstrates a transition from traditional web hosting to a modern, Event-Driven Architecture (EDA).
🏗️ Architecture Overview

The infrastructure is split into five logical layers to ensure modularity, security, and ease of maintenance.
🛰️ Layer 01: Networking (The Foundation)

    VPC: Custom Virtual Private Cloud with a 10.0.0.0/16 CIDR.

    Subnets: Public subnets for the Load Balancer and Private subnets for Application/Data tiers.

    Connectivity: NAT Gateways allow private resources to pull images/updates without being exposed to the public internet.

🎡 Layer 02: Compute Cluster

    ECS Cluster: A logical grouping for our Fargate tasks.

    Application Load Balancer (ALB): Handles SSL termination and distributes traffic across the container fleet.

🗄️ Layer 03: Data Tier

    RDS (PostgreSQL): Managed relational database for persistent survey data.

    ElastiCache (Redis): Provides high-performance caching and session management.

📦 Layer 04: Application Tier

    ECS Fargate: Serverless container execution.

    Formbricks App: Next.js application running in a "Role-less" configuration to bypass strict Lab IAM boundaries.

⚡ Layer 05: Event Engine

    API Gateway: Receives incoming webhooks from Formbricks.

    SQS: Buffers incoming survey events to prevent system overload.

    AWS Lambda: A serverless processor that consumes messages from the queue for downstream integration.

🛠️ Tech Stack
Category		Technology
Cloud Provider		AWS (Stockholm Region: eu-north-1)
IAC			Terraform (S3 Remote Backend + DynamoDB Locking)
Containerization	Docker, Amazon ECS (Fargate)
Database		PostgreSQL (RDS), Redis
Serverless		AWS Lambda, SQS, API Gateway

 
🚀 Deployment Guide
Prerequisites

    AWS CLI configured with a valid Lab Profile.

    Terraform installed locally.

    A "dummy" Lambda zip file for the Event Engine.

Execution Order

To respect resource dependencies, deploy in this specific order:
Bash

# 1. Setup Network
cd layers/01-networking && terraform apply

# 2. Setup Compute
cd ../02-compute-cluster && terraform apply

# 3. Setup Databases
cd ../03-data-tier && terraform apply

# 4. Deploy Application
cd ../04-formbricks-app && terraform apply

# 5. Deploy Event Engine
cd ../05-event-engine && terraform apply

🛡️ Security & Challenges

    IAM Restrictions: This project implements a "Hard-coded ARN" strategy to bypass iam:PassRole and iam:CreateRole restrictions found in AWS Academy environments.

    Network Isolation: All sensitive data (RDS/Redis) is isolated in private subnets with strict Security Group ingress rules.

📈 Next Steps

    [ ] Implement Route53 for custom domain mapping.

    [ ] Add CloudFront for global CDN caching.

    [ ] Migrate from "Hail Mary" role-less tasks to a dedicated Permissions Boundary role once Lab permissions are updated.


🛠️ Troubleshooting & Lab Workarounds

During the deployment in a restricted AWS Academy/Learner Lab environment, several "Access Denied" hurdles were overcome using specific architectural workarounds.
1. The iam:PassRole & iam:CreateRole Block

Problem: The lab environment restricts the creation of new IAM roles and prevents users from "passing" roles to ECS or Lambda services.
Symptoms: * api error AccessDenied: User is not authorized to perform: iam:CreateRole

    api error AccessDeniedException: User is not authorized to perform: iam:PassRole

Solution: * Implemented a "Hard-coded ARN" strategy. Instead of using Terraform resource or data blocks for IAM, the pre-existing LabRole ARN was supplied directly to the Task Definitions and Lambda functions.

    In cases where PassRole was still blocked, a "Role-less" configuration was used for public image pulls.

2. Resolving 503 Service Unavailable

Problem: The Application Load Balancer (ALB) returns a 503 error immediately after deployment.
Cause: This is typically a "Cold Start" issue. Formbricks (Next.js) performs database migrations on the first boot, which can take 2–5 minutes. During this time, the Target Group health checks fail because the app is not yet listening on port 3000.
Solution: Patience. Allow the ECS Task to move from PROVISIONING to RUNNING and wait for the Target Group status to switch to Healthy.
3. Resolving 500 Internal Server Error

Problem: The app is reachable but crashes with a 500 error.
Cause: Usually a mismatch in environment variables or a Security Group "handshake" failure between the App and the Database.
Solution: * Verified the DATABASE_URL format: postgresql://user:pass@endpoint:5432/db.

    Ensured the RDS Security Group allows inbound traffic from the newly created ECS Task Security Group.

📊 Infrastructure Map

To visualize the flow we built:

    Traffic enters via the ALB (Layer 02).

    ECS Fargate (Layer 04) processes the request, communicating with RDS/Redis (Layer 03).

    Webhooks are sent out to API Gateway (Layer 05).

    SQS queues the data for Lambda to process asynchronously.

🏁 Final Project Status

Status: Completed / Functional
Environment: AWS Academy / Learner Lab
IAC Version: Terraform v1.5+
