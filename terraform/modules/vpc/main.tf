# 1. Create VPC
# Provides an isolated virtual network for AWS resources.
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  # Enable DNS resolution and DNS hostnames
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "project-vpc"
  }
}


# 2. Create Public Subnets
# Used for Application Load Balancer and NAT Gateway.
resource "aws_subnet" "public" {

  # Create subnets based on the number of CIDR blocks
  count = length(var.public_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  # Automatically assign public IP to launched EC2 instances
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}


# 3. Create Private Application Subnets
# Used for EC2 application servers and Auto Scaling Group.
resource "aws_subnet" "app" {
  count = length(var.app_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.app_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  # Disable automatic public IP assignment
  map_public_ip_on_launch = false

  tags = {
    Name = "private-app-${count.index + 1}"
  }
}


# 4. Create Private Database Subnets
# Used for RDS MySQL database.
resource "aws_subnet" "db" {
  count = length(var.db_subnet_cidrs)

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  # Disable automatic public IP assignment
  map_public_ip_on_launch = false

  tags = {
    Name = "private-db-${count.index + 1}"
  }
}


# 5. Create Internet Gateway
# Provides internet connectivity for public subnets.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "project-igw"
  }
}


# 6. Create Public Route Table
# Routes internet traffic through the Internet Gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  # Route all external IPv4 traffic to Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}


# 7. Associate Public Subnets with Public Route Table
# Enables internet routing for all public subnets.
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}


# 8. Create Elastic IP
# Provides a static public IP address for the NAT Gateway.
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "project-nat-eip"
  }
}


# 9. Create NAT Gateway
# Allows private EC2 instances to access the internet
# without allowing unsolicited incoming internet connections.
resource "aws_nat_gateway" "nat" {

  # Attach Elastic IP to NAT Gateway
  allocation_id = aws_eip.nat.id

  # Deploy NAT Gateway in the first public subnet
  subnet_id = aws_subnet.public[0].id

  # Ensure Internet Gateway is created first
  depends_on = [aws_internet_gateway.igw]

  tags = {
    Name = "project-nat"
  }
}


# 10. Create Private Application Route Table
# Allows private EC2 instances to access the internet
# through the NAT Gateway for updates and package installation.
resource "aws_route_table" "app" {
  vpc_id = aws_vpc.main.id

  # Route external IPv4 traffic through NAT Gateway
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "private-app-route-table"
  }
}


# 11. Associate Application Subnets with Private Route Table
# Enables outbound internet connectivity for application servers.
resource "aws_route_table_association" "app" {
  count = length(var.app_subnet_cidrs)

  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = aws_route_table.app.id
}


# 12. Create Private Database Route Table
# Keeps database subnets isolated from the internet.
# Only local VPC routing is available.
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "private-db-route-table"
  }
}


# 13. Associate Database Subnets with Database Route Table
# Ensures database subnets have no direct internet route.
resource "aws_route_table_association" "db" {
  count = length(var.db_subnet_cidrs)

  subnet_id      = aws_subnet.db[count.index].id
  route_table_id = aws_route_table.db.id
}