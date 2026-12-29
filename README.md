# Terraform Practice Assignment 03

**Student:** Rehman Ahmad  
**Roll No:** SU92-BSCSM-S24-239  
**Subject:** DevOps

Terraform configuration for an AWS EC2 instance, private MySQL RDS database, and secured S3 bucket.

## Resources

- EC2: Amazon Linux 2023, t3.micro, public subnet, Apache test page.
- RDS: MySQL 8.0, db.t3.micro, 20 GB encrypted gp3 storage, private subnets, MySQL ingress restricted to the EC2 security group.
- S3: random-suffixed bucket, public access blocked, AES256 encryption, versioning enabled.
- Networking: dedicated VPC, public/private subnets, internet gateway, route table, and security groups.

## Requirements

Terraform 1.5+, AWS account, AWS CLI credentials configured, and permissions to create VPC, EC2, RDS, S3, and security groups.

## Deployment

1. Clone this repository.
2. Copy `terraform.tfvars.example` to `terraform.tfvars`.
3. Set `ssh_allowed_cidr` to your public IP with `/32` and set a strong database password.
4. Never commit `terraform.tfvars` or Terraform state.
5. Run:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan and approve only if the resources and charges are acceptable. Outputs include the EC2 ID/public IP, private RDS endpoint, and S3 bucket name. Visit `http://EC2_PUBLIC_IP` to test Apache. RDS is private and cannot be accessed directly from the public internet.

## Evidence

Capture genuine screenshots after running `terraform validate`, `terraform plan`, and `terraform apply`, plus the EC2, RDS, and S3 resources in AWS Console. No deployment screenshots are included because this repository has not been applied to an AWS account.

## Cleanup and cost

Run `terraform destroy` after capturing evidence. AWS resources can incur charges while running; check current regional pricing before applying. S3 is configured with `force_destroy = true` for this lab. This is a learning example, not a production architecture.
