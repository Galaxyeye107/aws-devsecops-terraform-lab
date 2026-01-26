from diagrams import Cluster, Diagram, Edge
from diagrams.aws.network import VPC, PublicSubnet, PrivateSubnet, InternetGateway, NATGateway, ElbApplicationLoadBalancer
from diagrams.aws.compute import Fargate, ECS
from diagrams.aws.database import RDS
from diagrams.aws.security import SecretsManager, IAMRole
from diagrams.aws.management import Cloudwatch
from diagrams.aws.storage import S3
from diagrams.onprem.client import User

# Cấu hình đồ họa để trông sắc nét hơn
graph_attr = {
    "fontsize": "20",
    "bgcolor": "white",
    "splines": "ortho", # Giúp đường kẻ vuông góc, chuyên nghiệp hơn
}

with Diagram("Kiến trúc DevSecOps Lab - High Level Design", 
             show=False, 
             direction="LR", 
             filename="architecture", 
             graph_attr=graph_attr):

    user = User("Client (Internet)")

    with Cluster("Quản lý & Bảo mật (Global Services)"):
        iam = IAMRole("IAM Execution Role")
        secrets = SecretsManager("RDS Secrets")
        logs = Cloudwatch("Logs /ecs/app")
        s3 = S3("S3 Media Assets")

    with Cluster("AWS Region: ap-southeast-1"):
        igw = InternetGateway("Internet Gateway")
        
        with Cluster("VPC: tritueviet-vpc"):
            
            with Cluster("Public Subnet (Traffic Entry)"):
                nat_gw = NATGateway("NAT Gateway")
                # Load Balancer (Đã chuẩn bị sẵn cho tương lai)
                alb = ElbApplicationLoadBalancer("ALB (Bypassed)")
                
            with Cluster("Private Subnet (Application Tier)"):
                with Cluster("ECS Cluster"):
                    web_task = Fargate("App Container\n(PHP/Nginx)")
            
            with Cluster("Data Subnet (Database Tier)"):
                db_instance = RDS("MySQL Multi-AZ")

    # --- LUỒNG DỮ LIỆU & KẾT NỐI ---

    # Traffic của người dùng đi qua IGW vào thẳng Task (theo setup hiện tại của bạn)
    user >> Edge(color="darkorange", label="HTTP/80") >> igw >> web_task
    
    # Quyền hạn và Bảo mật (Đường đứt nét)
    iam - Edge(color="brown", style="dashed") - web_task
    web_task >> Edge(label="Get Secret", color="red", style="dashed") >> secrets
    web_task >> Edge(label="Write Logs", color="blue", style="dashed") >> logs
    
    # Kết nối App & Storage
    web_task >> Edge(label="SQL/3306", color="darkgreen") >> db_instance
    web_task >> Edge(label="Upload/Download", color="darkgreen") >> s3
    
    # NAT Gateway hỗ trợ Private Task đi ra ngoài
    web_task >> nat_gw >> igw >> Edge(label="Update Packages")