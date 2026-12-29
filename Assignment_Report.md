# DevOps Assignment No. 3 — Terraform Practice

## Student Information

| Field | Details |
|---|---|
| Name | Rehman Ahmad |
| Roll Number | SU92-BSCSM-S24-239 |
| Subject | DevOps |
| Assignment | Terraform Practice |
| GitHub Repository | https://github.com/rehmanahmadd/Terraform-Practice-Assignment-03 |

## 1. Objective

Use Terraform Infrastructure as Code (IaC) to define AWS cloud resources: an EC2 virtual machine, a MySQL RDS database, and an S3 bucket.

## 2. Tools

- Terraform
- Amazon Web Services (AWS)
- AWS and Random Terraform providers
- GitHub for source-code version control

## 3. Infrastructure

**EC2:** Amazon Linux 2023 instance in a public subnet. User data installs Apache and publishes a simple test page.

**RDS:** MySQL 8.0 with 20 GB encrypted gp3 storage in private subnets. It is not publicly accessible; port 3306 is allowed only from the EC2 security group.

**S3:** Bucket with a random suffix, public access blocked, AES256 server-side encryption, and versioning enabled.

**Networking:** Dedicated VPC, public/private subnets, internet gateway, public route table, and separate EC2/RDS security groups.

## 4. Project Files

| File | Purpose |
|---|---|
| versions.tf | Terraform and provider version requirements |
| variables.tf | Region, instance type, SSH CIDR, and database credentials |
| main.tf | VPC, networking, EC2, RDS, and S3 resources |
| outputs.tf | Resource IDs, endpoint, and bucket name |
| terraform.tfvars.example | Sample input values |
| .gitignore | Excludes state, credentials, and generated files |
| README.md | Setup, deployment, evidence, and cleanup instructions |

## 5. Execution

Configure AWS credentials, copy the example variables file to terraform.tfvars, enter your public IP CIDR and a strong database password, then run:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
```

Review the plan and approve only if the resources and charges are acceptable. On successful deployment, Terraform displays the EC2 ID, public IP, private RDS endpoint, and S3 bucket name.

## 6. Screenshots and Results

Add genuine evidence after running the project:

1. Terminal showing successful Terraform initialization and validation.
2. Terminal showing the Terraform plan.
3. Terminal showing successful apply and output values.
4. AWS Console showing the EC2 instance.
5. AWS Console showing the RDS database.
6. AWS Console showing the S3 bucket and security settings.

These are evidence instructions, not claimed results. No AWS deployment has been performed by this report.

## 7. Conclusion

The configuration demonstrates Infrastructure as Code using Terraform. It provisions compute with EC2, managed relational storage with RDS MySQL, object storage with S3, and basic network/security controls.

## 8. Cleanup

After capturing the required evidence, run `terraform destroy` and confirm the operation to remove lab resources and avoid ongoing charges.
