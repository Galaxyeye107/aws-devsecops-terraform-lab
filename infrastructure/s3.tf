# 1. Khai báo S3 Bucket chính
resource "aws_s3_bucket" "app_data" {
  bucket = "${var.project_name}-data-storage" # Tên định danh duy nhất trên toàn cầu

  tags = {
    Name        = "${var.project_name}-s3"
    Environment = "Dev"
  }
}

# 2. Chặn hoàn toàn truy cập công cộng (Public Access)
# Đây là cấu hình quan trọng nhất để tránh rò rỉ dữ liệu
resource "aws_s3_bucket_public_access_block" "app_data_access" {
  bucket = aws_s3_bucket.app_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 3. Bật tính năng Versioning (Để khôi phục dữ liệu khi bị xóa nhầm hoặc tấn công)
resource "aws_s3_bucket_versioning" "app_data_versioning" {
  bucket = aws_s3_bucket.app_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

# 4. Mã hóa dữ liệu tĩnh (Encryption at rest)
resource "aws_s3_bucket_server_side_encryption_configuration" "app_data_encryption" {
  bucket = aws_s3_bucket.app_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}