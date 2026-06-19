# Project Bedrock — Production-Grade EKS Platform

**Student:** Dorcas Bamisile
**Student ID:** ALT/SOE/025/...
**Course:** Cloud Engineering — Karatu 2025

> A production-grade microservices platform on AWS EKS, built with Terraform, GitHub Actions CI/CD, and the AWS Retail Store Sample App.

🌐 **Live Store:** [http://k8s-retailap-retailin-3ed0b16afa-2006123406.us-east-1.elb.amazonaws.com/](http://k8s-retailap-retailin-3ed0b16afa-2006123406.us-east-1.elb.amazonaws.com/)

---
 
## Architecture Diagram

![Architecture Diagram](Capstone-architecture-diagram.png)

---


## Prerequisites

- AWS CLI configured with admin credentials
- Terraform >= 1.0
- `kubectl`, `eksctl`, `helm` installed
- WSL/Ubuntu or Linux environment

---

## Deployment Guide

### 1. Clone the repository

```bash
git clone https://github.com/Dorcas-BD/eks-production-platform.git
cd eks-production-platform/terraform
```

### 2. Initialize Terraform

```bash
terraform init
```

Remote state is stored in S3 — no local state files.

### 3. Apply infrastructure

```bash
terraform apply
```

This provisions the VPC, EKS cluster, RDS instances, DynamoDB table, S3 bucket, Lambda function, and IAM resources.

### 4. Configure kubectl

```bash
aws eks update-kubeconfig --name project-bedrock-cluster --region us-east-1
```

### 5. Deploy the application

The retail store app is deployed to the `retail-app` namespace and configured to use managed AWS data services:

- **Catalog** → RDS MySQL
- **Orders** → RDS PostgreSQL
- **Carts** → DynamoDB `bedrock-carts`
- **RabbitMQ / Redis** → in-cluster pods (per brief)

```bash
kubectl get pods -n retail-app
```

### 6. Install AWS Load Balancer Controller

```bash
helm repo add eks https://aws.github.io/eks-charts && helm repo update

helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=project-bedrock-cluster \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set region=us-east-1
```

### 7. Apply Ingress and RBAC

```bash
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/rbac.yaml
```

---

## CI/CD Pipeline

### Plan on Pull Request

1. Create a branch and make Terraform changes
2. Open a Pull Request to `master`
3. GitHub Actions runs `terraform plan` automatically
4. Plan output is posted as a PR comment for review

### Apply on Merge

1. Review the plan in the PR comment
2. Merge the PR to `master`
3. GitHub Actions runs `terraform apply`
4. Infrastructure changes are live on AWS

**Required GitHub Secrets:**

| Secret | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | Admin IAM access key |
| `AWS_SECRET_ACCESS_KEY` | Admin IAM secret key |

---

## Observability

CloudWatch logging is enabled for:
- **EKS Control Plane** — API, Audit, Authenticator, ControllerManager, Scheduler
- **Container logs** — via CloudWatch Observability EKS Add-on

Log groups appear under `/aws/eks/project-bedrock-cluster/` and `/aws/containerinsights/`.

---

## Serverless — S3 + Lambda

Uploading any file to `bedrock-assets-alt-soe-025-4904` automatically triggers `bedrock-asset-processor`, which logs:

```
Image received: <filename>
```

to CloudWatch Logs under `/aws/lambda/bedrock-asset-processor`.

Test it:

```bash
aws s3 cp ./any-file.jpg s3://bedrock-assets-alt-soe-025-4904/test.jpg --region us-east-1
aws logs tail /aws/lambda/bedrock-asset-processor --since 5m --region us-east-1
```

---

## Developer Access (bedrock-dev-view)

The `bedrock-dev-view` IAM user has:
- **AWS Console:** ReadOnlyAccess managed policy
- **Kubernetes:** Mapped to the `view` ClusterRole in `retail-app` namespace
- **S3:** `s3:PutObject` on `bedrock-assets-alt-soe-025-4904`

```bash
# Should succeed
kubectl get pods -n retail-app

# Should fail (read-only)
kubectl delete pod <pod-name> -n retail-app
```

---

## Grading Data

`grading.json` is committed to the root of this repository and contains all required Terraform outputs.

Generated with:

```bash
terraform output -json > grading.json
```

---

## Resource Tags

All AWS resources are tagged:

```
Project: karatu-2025-capstone
```
