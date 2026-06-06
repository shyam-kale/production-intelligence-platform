terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  # Remote state storage in S3 with DynamoDB locking
  backend "s3" {
    bucket         = "pip-terraform-state-shyam"
    key            = "production-intelligence/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "pip-terraform-locks"
    
    # Optional: Enable versioning for state file
    # versioning = true
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "ProductionIntelligence"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}
