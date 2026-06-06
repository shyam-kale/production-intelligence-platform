# Production Environment Configuration

environment = "production"
aws_region  = "ap-south-1"

# VPC Configuration
vpc_cidr           = "10.1.0.0/16"
availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]

# RDS Configuration
db_instance_class     = "db.t3.medium"
db_allocated_storage  = 100
db_name              = "pip_db_prod"
db_username          = "pip_admin"
db_multi_az          = true
db_backup_retention  = 7
db_skip_final_snapshot = false

# EKS Configuration (if using)
eks_cluster_version      = "1.28"
eks_node_instance_types  = ["t3.medium"]
eks_desired_capacity     = 2
eks_min_capacity         = 2
eks_max_capacity         = 10

# S3 Configuration
s3_bucket_name = "production-intelligence-reports-prod-shyam"

# CloudWatch Configuration
cw_log_retention_days = 30

# Tags
tags = {
  Project     = "ProductionIntelligence"
  Environment = "production"
  ManagedBy   = "Terraform"
  Owner       = "OpsTeam"
  CostCenter  = "Engineering"
}
