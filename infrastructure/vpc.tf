# =============================================================================
# 1. VPC CHÍNH (THE FOUNDATION)
# =============================================================================
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true # Hỗ trợ phân giải tên miền nội bộ cho Microservices
  enable_dns_support   = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# =============================================================================
# 2. INTERNET GATEWAY (CỬA NGÕ CÔNG CỘNG)
# =============================================================================
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# =============================================================================
# 3. CẤU HÌNH SUBNETS (PHÂN ĐOẠN MẠNG)
# Chúng ta chia làm 2 Availability Zones (AZ) để đạt High Availability (HA)
# =============================================================================

# --- PUBLIC SUBNETS (Nơi đặt Load Balancer - Có IP Public) ---
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-1a"
  map_public_ip_on_launch = true # Bắt buộc cho Public Subnet

  tags = { Name = "${var.project_name}-public-1" }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-1b"
  map_public_ip_on_launch = true

  tags = { Name = "${var.project_name}-public-2" }
}

# --- PRIVATE SUBNETS (Nơi đặt App & DB - Tuyệt đối không có IP Public) ---
resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "ap-southeast-1a"

  tags = { Name = "${var.project_name}-private-1" }
}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.4.0/24"
  availability_zone = "ap-southeast-1b"

  tags = { Name = "${var.project_name}-private-2" }
}

# =============================================================================
# 4. NAT GATEWAY (LỐI THOÁT MỘT CHIỀU CHO VÙNG KÍN)
# Cho phép App trong Private Subnet đi ra ngoài (tải thư viện, gọi API Gemini/OpenAI) 
# nhưng chặn hacker từ ngoài đi vào.
# =============================================================================
resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_1.id # Phải nằm ở Public để thấy đường ra IGW

  tags = { Name = "${var.project_name}-nat" }
}

# =============================================================================
# 5. CẤU HÌNH ROUTE TABLES (BẢN ĐỒ ĐƯỜNG ĐI)
# Theo đúng chuẩn XML: Tách riêng Route Table để quản lý rủi ro độc lập
# =============================================================================

# --- Route Table cho Public (Đi qua Internet Gateway) ---
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = { Name = "${var.project_name}-public-rt" }
}

resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# --- Route Table cho Private 1 (Đi qua NAT Gateway) ---
resource "aws_route_table" "private_1" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }
  tags = { Name = "${var.project_name}-private-rt-1" }
}

resource "aws_route_table_association" "private_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.private_1.id
}

# --- Route Table cho Private 2 (Đi qua NAT Gateway) ---
resource "aws_route_table" "private_2" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }
  tags = { Name = "${var.project_name}-private-rt-2" }
}

resource "aws_route_table_association" "private_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.private_2.id
}