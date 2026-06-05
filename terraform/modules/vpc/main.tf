resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true


  tags = {
    Name    = "project-bedrock-vpc"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet("10.0.0.0/16", 8, count.index)
  availability_zone       = ["us-east-1a", "us-east-1b"][count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "bedrock-public-${count.index}"
    # tell the AWS Load Balancer Controller which subnets to put the ALB in
    "kubernetes.io/role/elb" = "1"
    Project                  = "karatu-2025-capstone"
  }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet("10.0.0.0/16", 8, count.index + 10)
  availability_zone = ["us-east-1a", "us-east-1b"][count.index]


  tags = {
    Name                              = "bedrock-private-${count.index}"
    "kubernetes.io/role/internal-elb" = "1"
    Project                           = "karatu-2025-capstone"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "bedrock-igw"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Project = "karatu-2025-capstone"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id
  depends_on    = [aws_internet_gateway.igw]

  tags = {
    Name    = "bedrock-nat"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name    = "bedrock-public-rt"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name    = "bedrock-private-rt"
    Project = "karatu-2025-capstone"
  }
}

resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
