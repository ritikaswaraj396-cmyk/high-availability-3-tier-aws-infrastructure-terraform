# High Availability 3-Tier AWS Infrastructure Using Terraform

## Project Overview

This project demonstrates the design and deployment of a highly available, scalable, and secure 3-tier architecture on Amazon Web Services (AWS) using Terraform (Infrastructure as Code).

The infrastructure is designed to separate the web, application, and database layers while ensuring security, scalability, and reliability across multiple Availability Zones.

## Architecture

The project consists of three layers:

1. **Web Tier:** Application Load Balancer distributes incoming traffic across EC2 instances.
2. **Application Tier:** EC2 instances managed through Auto Scaling Group to provide scalability and availability.
3. **Database Tier:** Amazon RDS deployed in private subnets for secure database management.

## AWS Services Used

- Amazon VPC
- Public and Private Subnets
- Internet Gateway
- NAT Gateway
- Application Load Balancer (ALB)
- Amazon EC2
- Auto Scaling Group
- Amazon RDS
- AWS IAM
- Security Groups
- Amazon S3
- Amazon CloudWatch

## Tools & Technologies

- Terraform
- AWS CLI
- Git
- GitHub
- Linux / Bash
- Infrastructure as Code (IaC)

## Project Structure

```text
aws-3tier-terraform-project/
│
├── modules/
│   ├── vpc/
│   ├── alb/
│   ├── ec2/
│   ├── rds/
│   └── security/
│
├── scripts/
│   └── install-app.sh
│
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
├── terraform.tfvars
└── README.md
```

## Deployment Steps

**Step 1: Clone the Repository**

```bash
git clone <repository-url>
cd aws-3tier-terraform-project
```

**Step 2: Configure AWS Credentials**

```bash
aws configure
```

**Step 3: Initialize Terraform**

```bash
terraform init
```

**Step 4: Validate Configuration**

```bash
terraform validate
```

**Step 5: Review Infrastructure Plan**

```bash
terraform plan
```

**Step 6: Deploy Infrastructure**

```bash
terraform apply
```

**Step 7: Destroy Infrastructure**

```bash
terraform destroy
```

## Project Objectives

- Automate AWS infrastructure provisioning using Terraform.
- Implement a highly available 3-tier architecture.
- Configure secure networking using public and private subnets.
- Implement load balancing and auto scaling.
- Deploy and manage cloud infrastructure using Infrastructure as Code.
- Understand AWS networking, security, and monitoring.

## Learning Outcomes

Hands-on experience with AWS cloud infrastructure, Terraform modules, infrastructure automation, networking, security, scalability, and DevOps practices.



