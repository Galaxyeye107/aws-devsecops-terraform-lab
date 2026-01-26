# 🚀 AWS DevSecOps Terraform Lab

Dự án này triển khai một hạ tầng Microservices bảo mật trên AWS sử dụng Terraform, tuân thủ các tiêu chuẩn DevSecOps.

## 🏗️ Kiến trúc hệ thống (System Architecture)

Dưới đây là sơ đồ hạ tầng được vẽ tự động bằng công cụ **Diagrams as Code**:

![Architecture Diagram](./diagrams/architecture.png)

### Các thành phần chính:
* **VPC Networking**: Chia subnet Public/Private để cô lập tài nguyên.
* **ECS Fargate**: Chạy ứng dụng Containerized mà không cần quản lý máy chủ.
* **RDS MySQL**: Cơ sở dữ liệu được đặt trong vùng an toàn (Private Subnet).
* **Secrets Manager**: Quản lý mật khẩu tập trung và mã hóa.
* **CloudWatch Logs**: Hệ thống giám sát và ghi nhật ký tập trung.