# =============================================================================
# 1. TẠO ROLE (THẺ BÀI) CHO ECS
# Role này cho phép dịch vụ ECS "mượn danh nghĩa" để thực hiện các hành động trên AWS
# =============================================================================
# Gắn policy mặc định của AWS cho ECS Execution (thực hiện có thể làm dư thừa so với cấu hình chi tiết nhưng sẽ đẩy nhanh tiến độ triển khai dev)
/*resource "aws_iam_role_policy_attachment" "ecs_execution_standard" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}*/
# =============================================================================
resource "aws_iam_role" "ecs_task_role" {
  name = "${var.project_name}-ecs-task-role"

  # Cho phép các Task của ECS thực hiện AssumeRole
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

# =============================================================================
# 2. ĐỊNH NGHĨA QUYỀN TRUY CẬP S3 (CUSTOM POLICY)
# Tuân thủ nguyên tắc Quyền hạn tối thiểu (Least Privilege)
# =============================================================================
resource "aws_iam_policy" "s3_access_policy" {
  name        = "${var.project_name}-s3-access"
  description = "Cho phep container doc ghi file vao S3 cua dự án"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
        Resource = [
          aws_s3_bucket.app_data.arn,
          "${aws_s3_bucket.app_data.arn}/*"
        ]
      }
    ]
  })
}

# Gắn quyền S3 vào Role
resource "aws_iam_role_policy_attachment" "ecs_s3_attach" {
  role       = aws_iam_role.ecs_task_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# =============================================================================
# 3. QUYỀN SINH TỬ: LOGS, SECRETS VÀ ECR (CORE POLICY)
# Phần này giúp giải quyết lỗi AccessDenied khi khởi tạo Container và ghi log
# =============================================================================
resource "aws_iam_role_policy" "ecs_core_policy" {
  name = "${var.project_name}-ecs-core-policy"
  role = aws_iam_role.ecs_task_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # Quyền lấy mật khẩu Database từ Secrets Manager
      {
        Effect   = "Allow"
        Action   = [
          "secretsmanager:GetSecretValue",
          "kms:Decrypt"
        ]
        Resource = "*" # Để "*" cho phép lấy bất kỳ secret nào của dự án hoặc chỉ định ARN cụ thể
      },
      # Quyền tạo Log Stream và ghi Log vào CloudWatch (Sửa lỗi failed to validate logger args)
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      },
      # Quyền kéo Image từ Docker Hub hoặc ECR (Sửa lỗi CannotPullContainerError)
      {
        Effect   = "Allow"
        Action   = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchGetImage"
        ]
        Resource = "*"
      }
    ]
  })
}