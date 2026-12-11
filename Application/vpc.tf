# data "aws_availability_zones" "available" {
#   filter {
#     name   = "opt-in-status"
#     values = ["opt-in-not-required"]
#   }
# }

# module "vpc" {
#   source  = "terraform-aws-modules/vpc/aws"
#   version = "~> 5.16"

#   name = "${var.cluster_name}-vpc"
#   cidr = "10.0.0.0/16"

#   # 2 AZs x 2 subnets per AZ (1 public + 1 private) = 4 subnets total (EKS minimum)
#   azs             = slice(data.aws_availability_zones.available.names, 0, 2)
#   public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
#   private_subnets = ["10.0.16.0/20", "10.0.32.0/20"] # 4,096 IPs per AZ for VPC CNI

#   # Single NAT Gateway to save ~$65/mo in practice environment
#   enable_nat_gateway     = true
#   single_nat_gateway     = true
#   one_nat_gateway_per_az = false

#   enable_dns_hostnames = true
#   enable_dns_support   = true

#   # Tags required by AWS Load Balancer Controller & Karpenter
#   public_subnet_tags = {
#     "kubernetes.io/role/elb" = 1
#   }

#   private_subnet_tags = {
#     "kubernetes.io/role/internal-elb" = 1
#     "karpenter.sh/discovery"          = var.cluster_name
#   }
# }

# # Free S3 Gateway Endpoint (keeps ECR image pulls & logs off NAT Gateway)
# resource "aws_vpc_endpoint" "s3" {
#   vpc_id            = module.vpc.vpc_id
#   service_name      = "com.amazonaws.${var.region}.s3"
#   vpc_endpoint_type = "Gateway"
#   route_table_ids   = module.vpc.private_route_table_ids
# }