# 1. Tạo Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id] # Dùng SG đã tạo
  subnets            = [aws_subnet.public_1.id, aws_subnet.public_2.id] # Chạy trên 2 AZ để dự phòng
}

# 2. Tạo Target Group (Nơi tập hợp các container của App)
resource "aws_lb_target_group" "app_tg" {
  name        = "${var.project_name}-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "ip" # Bắt buộc khi dùng Fargate

  health_check {
    path                = "/" # Kiểm tra trang chủ
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# 3. Tạo Listener (Lắng nghe cổng 80)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg.arn
  }
}