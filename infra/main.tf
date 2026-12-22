provider "aws" {
  region = "eu-north-1"
}

data "aws_caller_identity" "current" {}

# 1. VPC (Gratuit)
resource "aws_vpc" "lab" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "api-v0-lab-vpc"
  }
}

# 2. Internet Gateway (Gratuit)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.lab.id

  tags = {
    Name = "api-v0-lab-igw"
  }
}

# 3. Subnet Public (Gratuit)
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.lab.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "api-v0-public-subnet"
  }
}

# 4. Subnet Privé (Gratuit - pas de NAT Gateway donc 0 €)
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.lab.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-north-1a"

  tags = {
    Name = "api-v0-private-subnet"
  }
}

# 5. Table de routage publique -> Internet Gateway (Gratuit)
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "api-v0-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 6. Security Group pour l'API (Gratuit)
resource "aws_security_group" "api_sg" {
  name        = "api-v0-lab-sg"
  description = "Autorise HTTP sur 8000 pour l API V0"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description = "API FastAPI"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "api-v0-lab-sg"
  }
}

# 7. Registre Docker privé ECR (500 Mo/mois gratuits en Free Tier)
resource "aws_ecr_repository" "api" {
  name                 = "api-docker-v0"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "vpc_id" {
  value = aws_vpc.lab.id
}

output "ecr_repository_url" {
  value = aws_ecr_repository.api.repository_url
}