# 1. Định nghĩa Subnet Group - Chỉ chọn các Private Subnets
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "${var.project_name}-db-subnets"
  # DevSecOps: Chỉ đặt DB trong vùng Private, không bao giờ ở Public
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id] 

  tags = { Name = "${var.project_name}-db-subnet-group" }
}

# 2. Security Group riêng cho Database (Bức tường lửa tầng DB)
resource "aws_security_group" "db_sg" {
  name        = "${var.project_name}-db-sg"
  description = "Chi cho phep ung dung ket noi vao DB"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    # DevSecOps: CHỈ cho phép traffic đến từ Security Group của App
    security_groups = [aws_security_group.app_sg.id] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Khởi tạo RDS Aurora Cluster
/*resource "aws_rds_cluster" "db_cluster" {
  cluster_identifier      = "${var.project_name}-db-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "8.0.mysql_aurora.3.05.2"
  database_name           = "tritueviet"
  master_username         = "admin"
  # TẠM THỜI: Chúng ta sẽ dùng pass tạm, Giai đoạn sau sẽ dùng Secrets Manager
  master_password         = "SecurePass123!" 
  
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.db_sg.id]
  
  storage_encrypted       = true # Luôn mã hóa dữ liệu tĩnh
  skip_final_snapshot     = true # Chỉ dùng cho môi trường Lab/Dev
  
  backup_retention_period = 1
  preferred_backup_window = "19:00-21:00"
}*/

# 4. Instance chạy trong Cluster (Sử dụng loại Serverless để tiết kiệm)
/*resource "aws_rds_cluster_instance" "db_instances" {
  identifier         = "${var.project_name}-db-instance"
  cluster_identifier = aws_rds_cluster.db_cluster.id
  instance_class     = "db.t3.medium" # Hoặc db.serverless nếu muốn cấu hình tự scale
  engine             = aws_rds_cluster.db_cluster.engine
  engine_version     = aws_rds_cluster.db_cluster.engine_version
} */
# 5. Sử dụng RDS Instance thay vì RDS Cluster để hưởng Free Tier
resource "aws_db_instance" "db" {
  allocated_storage    = 20 # Mức tối thiểu cho Free Tier
  identifier           = "${var.project_name}-db-instance"
  db_name              = "tritueviet"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro" # Loại máy chủ nằm trong Free Tier
  username             = "admin"
  password             = jsondecode(aws_secretsmanager_secret_version.db_password_val.secret_string)["password"]
  
  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  
  storage_encrypted    = true
  skip_final_snapshot  = true
  publicly_accessible  = false # Tuyệt đối không mở ra internet
}