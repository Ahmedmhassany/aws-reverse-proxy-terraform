resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name                = "reverse-proxy-vpc"
    JenkinsPipelineTest = "apply-test"
  }
}

resource "aws_subnet" "public_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.0.0/20"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "reverse-proxy-subnet-public1-eu-north-1a"
  }
}

resource "aws_subnet" "public_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.16.0/20"
  availability_zone       = "eu-north-1b"
  map_public_ip_on_launch = true

  tags = {
    Name = "reverse-proxy-subnet-public2-eu-north-1b"
  }
}

resource "aws_subnet" "private_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.128.0/20"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "reverse-proxy-subnet-private1-eu-north-1a"
  }
}

resource "aws_subnet" "private_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.144.0/20"
  availability_zone       = "eu-north-1b"
  map_public_ip_on_launch = false

  tags = {
    Name = "reverse-proxy-subnet-private2-eu-north-1b"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "reverse-proxy-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "reverse-proxy-rtb-public"
  }
}

resource "aws_route_table" "private_1a" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "reverse-proxy-rtb-private1-eu-north-1a"
  }
}

resource "aws_route_table" "private_1b" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "reverse-proxy-rtb-private2-eu-north-1b"
  }
}

resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_1a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_1b" {
  subnet_id      = aws_subnet.public_1b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_1a" {
  subnet_id      = aws_subnet.private_1a.id
  route_table_id = aws_route_table.private_1a.id
}

resource "aws_route_table_association" "private_1b" {
  subnet_id      = aws_subnet.private_1b.id
  route_table_id = aws_route_table.private_1b.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.eu-north-1.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.private_1a.id,
    aws_route_table.private_1b.id
  ]

  tags = {
    Name = "reverse-proxy-s3-endpoint"
  }
}

resource "aws_security_group" "public_alb" {
  name        = "public-alb-sg"
  description = "Security group for Public ALB"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "nginx_proxy" {
  name        = "nginx-proxy-sg"
  description = "Allow traffic from Public ALB to Nginx"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "internal_alb" {
  name        = "internal-alb-sg"
  description = "Security group for Internal ALB"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "app_servers" {
  name        = "app-servers-sg"
  description = "Allow traffic from Internal ALB to Application Servers"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "eice_endpoint" {
  name        = "eice-endpoint-sg"
  description = "allow"
  vpc_id      = aws_vpc.main.id
}

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id
}
