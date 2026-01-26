# 1. Security Group cho Application Load Balancer (ALB)
# Đứng ở Public Subnet để nhận traffic từ người dùng
resource "aws_security_group" "alb_sg" {
  name        = "${var.project_name}-alb-sg"
  description = "Cho phep traffic HTTP/HTTPS vao tu internet"
  vpc_id      = aws_vpc.main.id

  # Inbound: Chỉ mở cổng 80/443 cho toàn thế giới
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound: Cho phép ALB gửi request tới các service bên trong
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-alb-sg" }
}

# 2. Security Group cho Ứng dụng (ECS Service)
# Đứng ở Private Subnet
resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-app-sg"
  description = "Chi nhan traffic tu ALB Security Group"
  vpc_id      = aws_vpc.main.id

  # DevSecOps Logic: Thay vì dùng CIDR 0.0.0.0/0, ta dùng ID của SG phía trước
  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    cidr_blocks     = ["0.0.0.0/0"] # DUNG CHO TEST TẠM THỜI KHI CHƯA CÓ ALB
    #security_groups = [aws_security_group.alb_sg.id] # CHỈ tin tưởng ALB
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-app-sg" }
}