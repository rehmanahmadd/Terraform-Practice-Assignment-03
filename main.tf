data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_vpc" "assignment" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "terraform-assignment-vpc" }
}

resource "aws_internet_gateway" "assignment" {
  vpc_id = aws_vpc.assignment.id
  tags   = { Name = "terraform-assignment-igw" }
}

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.assignment.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags = { Name = "terraform-assignment-public-a" }
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.assignment.id
  cidr_block        = "10.20.11.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = { Name = "terraform-assignment-private-a" }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.assignment.id
  cidr_block        = "10.20.12.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]
  tags = { Name = "terraform-assignment-private-b" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.assignment.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.assignment.id
  }

  tags = { Name = "terraform-assignment-public-rt" }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "ec2" {
  name        = "terraform-assignment-ec2-sg"
  description = "SSH restricted to supplied CIDR; HTTP for web test."
  vpc_id      = aws_vpc.assignment.id

  ingress {
    description = "SSH from user's IP range"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "terraform-assignment-ec2-sg" }
}

resource "aws_security_group" "rds" {
  name        = "terraform-assignment-rds-sg"
  description = "MySQL allowed only from EC2 security group."
  vpc_id      = aws_vpc.assignment.id

  ingress {
    description     = "MySQL from EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "terraform-assignment-rds-sg" }
}

resource "aws_instance" "web" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y httpd
    systemctl enable --now httpd
    echo "<h1>Terraform EC2 instance is running</h1>" > /var/www/html/index.html
  EOF

  tags = { Name = "terraform-assignment-ec2" }
}

resource "aws_db_subnet_group" "mysql" {
  name       = "terraform-assignment-db-subnets"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  tags       = { Name = "terraform-assignment-db-subnets" }
}

resource "aws_db_instance" "mysql" {
  identifier              = "terraform-assignment-mysql"
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp3"
  storage_encrypted       = true
  db_name                 = "assignmentdb"
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = aws_db_subnet_group.mysql.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  publicly_accessible     = false
  backup_retention_period = 0
  skip_final_snapshot     = true
  deletion_protection     = false
  tags = { Name = "terraform-assignment-mysql" }
}

resource "aws_s3_bucket" "assignment" {
  bucket        = "terraform-practice-${random_id.bucket_suffix.hex}"
  force_destroy = true
  tags          = { Name = "terraform-practice-assignment" }
}

resource "aws_s3_bucket_public_access_block" "assignment" {
  bucket                  = aws_s3_bucket.assignment.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "assignment" {
  bucket = aws_s3_bucket.assignment.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "assignment" {
  bucket = aws_s3_bucket.assignment.id

  versioning_configuration {
    status = "Enabled"
  }
}
