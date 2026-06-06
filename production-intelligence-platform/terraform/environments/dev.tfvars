# Development Environment Configuration

environment = "dev"
aws_region  = "ap-south-1"

# VPC Configuration
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["ap-south-1a", "ap-south-1b"]

# RDS Configuration
db_instance_class     = "db.t3.micro"
db_allocated_storage  = 20
db_name              = "pip_db_dev"
db_username          = "pip_admin"
db_multi_az          = false
db_backup_retention  = 1
db_skip_final_snapshot = true

# EKS Configuration (if using)
eks_cluster_version      = "1.28"
eks_node_instance_types  = ["t3.small"]
eks_desired_capacity     = 1
eks_min_capacity         = 1
eks_max_capacity         = 2

# S3 Configuration
s3_bucket_name = "production-intelligence-reports-dev-shyam"

# CloudWatch Configuration
cw_log_retention_days = 7

# Tags
tags = {
  Project     = "ProductionIntelligence"
  Environment = "dev"
  ManagedBy   = "Terraform"
  Owner       = "DevTeam"
}
