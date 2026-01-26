resource "aws_ecs_service" "main" {
  name            = "${var.project_name}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 1 # Chạy 2 container để dự phòng
  launch_type     = "FARGATE"

  network_configuration {
    # TẠM THỜI đưa vào Public Subnet để có Public IP truy cập trực tiếp
    subnets          = [aws_subnet.public_1.id, aws_subnet.public_2.id]
    #subnets          = [aws_subnet.private_1.id, aws_subnet.private_2.id]
    security_groups  = [aws_security_group.app_sg.id]
    assign_public_ip = true # BẬT để lấy IP truy cập không cần ALB
    #assign_public_ip = false # Bảo mật: Container không có IP công cộng
  }
  /* Comment de test do free tier khong ho tro ALB
  load_balancer {
    target_group_arn = aws_lb_target_group.app_tg.arn
    container_name   = "web-app"
    container_port   = 80
  } */
}