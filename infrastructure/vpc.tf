# 1. Tạo VPC chính
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true # Cần thiết để các dịch vụ AWS nhận diện nhau qua tên miền
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# 2. Tạo Internet Gateway (Cửa ngõ ra internet cho Public Subnet)
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# 3. Tạo Public Subnet (Nơi đặt Load Balancer)
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-1a"
  map_public_ip_on_launch = true # Tự động cấp IP công cộng cho các tài nguyên ở đây

  tags = {
    Name = "${var.project_name}-public-1"
  }
}

# 4. Tạo Private Subnet (Nơi đặt Application - ECS)
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-southeast-1a"

  tags = {
    Name = "${var.project_name}-private-1"
  }
}

# Thêm Public Subnet 2
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-1b" # Zone khác zone 1
  map_public_ip_on_launch = true
  tags = { Name = "${var.project_name}-public-2" }
}

# Thêm Private Subnet 2
resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "ap-southeast-1b" # Zone khác zone 1
  tags = { Name = "${var.project_name}-private-2" }
}
# 5. NAT Gateway (Giúp App trong Private Subnet tải update nhưng chặn chiều xâm nhập từ ngoài)
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_1.id # NAT phải nằm ở Public Subnet

  tags = {
    Name = "${var.project_name}-nat"
  }
}