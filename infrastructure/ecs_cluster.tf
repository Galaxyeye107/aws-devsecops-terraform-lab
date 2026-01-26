# 1. Khởi tạo ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-cluster"

  # Bật tính năng giám sát chuyên sâu để phát hiện bất thường bảo mật
  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = {
    Name = "${var.project_name}-cluster"
  }
}

# 2. Cấu hình Capacity Provider (Sử dụng FARGATE để bảo mật hơn)
# DevSecOps Note: Fargate là Serverless, bạn không cần quản lý hệ điều hành của EC2, 
# giảm thiểu rủi ro bị hack qua lỗ hổng OS.
resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name = aws_ecs_cluster.main.name

  capacity_providers = ["FARGATE", "FARGATE_SPOT"]

  default_capacity_provider_strategy {
    base              = 1
    weight            = 100
    capacity_provider = "FARGATE"
  }
}