
Infrastructure as Code (IaC) project that provisions a scalable AWS environment using **Terraform**. The infrastructure is designed to automatically respond to traffic spikes by leveraging **Auto Scaling**, **Application Load Balancer**, and **CloudWatch**, while serving a static frontend from **Amazon S3**.

---

## 📌 Overview

This project demonstrates how to build a highly available and scalable web infrastructure on AWS.

The environment automatically creates the required networking resources, deploys EC2 instances behind an Application Load Balancer, monitors CPU utilization with CloudWatch, and scales the infrastructure up or down based on demand.

A static frontend is also deployed to an S3 bucket configured for Static Website Hosting.

---

## 🏗️ Architecture

The infrastructure includes:

- Amazon VPC
- Two Public Subnets (Multi-AZ)
- Internet Gateway
- Route Table
- Security Group
- Application Load Balancer (ALB)
- Target Group
- HTTP Listener
- Launch Template
- Auto Scaling Group
- CloudWatch Alarms
- Amazon S3 Static Website

---

## ⚙️ Auto Scaling Configuration

| Configuration | Value |
|--------------|-------|
| Minimum Instances | 2 |
| Maximum Instances | 4 |
| Scale Out | CPU ≥ 70% |
| Scale In | CPU ≤ 40% |

CloudWatch continuously monitors CPU utilization.

When CPU usage reaches **70% or higher**, a new EC2 instance is automatically launched.

When CPU usage falls to **40% or lower**, one instance is automatically terminated.

---

## 📂 Project Structure

```text
.
├── main.tf
├── variables.tf
├── outputs.tf
├── user_data.sh
├── index.html
├── .terraform.lock.hcl
├── terraform.tfstate
├── terraform.tfstate.backup
└── .gitignore
```

---

## ☁️ AWS Resources

This Terraform project provisions:

- VPC
- Public Subnets
- Internet Gateway
- Route Table
- Security Group
- Application Load Balancer
- Target Group
- Launch Template
- Auto Scaling Group
- CloudWatch Alarms
- Amazon Linux 2023 EC2 Instances
- Amazon S3 Bucket (Static Website Hosting)

---

## 📋 Prerequisites

Before deploying, ensure you have:

- Terraform 1.x or later
- AWS CLI configured
- AWS account with appropriate permissions
- Valid AWS credentials

---

## 🚀 Deployment

Initialize Terraform:

```bash
terraform init
```

Review the execution plan:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

Destroy all resources:

```bash
terraform destroy
```

---

## 🌐 Outputs

After a successful deployment, Terraform provides:

### Backend Load Balancer URL

The public DNS of the Application Load Balancer.

Example:

```
http://xxxxxxxx.eu-west-1.elb.amazonaws.com
```

---

### Frontend Website URL

Public URL of the static website hosted on Amazon S3.

Example:

```
http://bucket-name.s3-website-eu-west-1.amazonaws.com
```

---

## 🔄 Infrastructure Workflow

1. User accesses the static website hosted on Amazon S3.
2. The frontend sends requests to the Application Load Balancer.
3. The Load Balancer distributes traffic across EC2 instances.
4. CloudWatch monitors CPU utilization.
5. Auto Scaling automatically adds or removes instances based on the configured thresholds.

---

## 🛠️ Technologies

- Terraform
- AWS EC2
- Amazon VPC
- Application Load Balancer
- Auto Scaling
- Amazon CloudWatch
- Amazon S3
- Amazon Linux 2023

---

## 🎯 Project Goal

The objective of this project is to demonstrate Infrastructure as Code (IaC) principles by deploying an AWS environment capable of handling traffic spikes through automatic horizontal scaling.

This project showcases the integration of networking, compute, monitoring, and storage services using Terraform to build a resilient and scalable cloud architecture.

---

## 📄 License

This project was developed for educational and portfolio purposes.
