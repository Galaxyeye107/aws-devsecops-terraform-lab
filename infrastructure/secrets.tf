# 1. Khai báo "vỏ" của Secret (Két sắt)
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.project_name}-db-password-v3" # Đổi v3 để tránh trùng tên cũ nếu có
  recovery_window_in_days = 0 # Xóa ngay lập tức nếu destroy (tiết kiệm chi phí Lab)
}

# 2. Khai báo "giá trị" bên trong Secret (Mật khẩu thực tế)
# Đây chính là tài nguyên "db_password_val" mà file rds.tf đang tìm kiếm
resource "aws_secretsmanager_secret_version" "db_password_val" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = "admin"
    password = "YourStrongPassword123!" # Thay bằng mật khẩu của bạn
  })
}