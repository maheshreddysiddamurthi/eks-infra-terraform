# # prod/iam.tf
# data "aws_caller_identity" "current" {}

# # Role 1: Full Cluster Admin (Temporary 1-hour sessions)
# resource "aws_iam_role" "eksadmin" {
#   name                 = "${var.cluster_name}-admin-role"
#   max_session_duration = 3600 # 1 hour

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect    = "Allow"
#         Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
#         Action    = "sts:AssumeRole"
#         # Uncomment below in real prod to force MFA before assuming the admin role:
#         # Condition = { Bool = { "aws:MultiFactorAuthPresent" = "true" } }
#       }
#     ]
#   })
# }

# # Role 2: Read-Only Access (Temporary 1-hour sessions)
# resource "aws_iam_role" "eksreadonly" {
#   name                 = "${var.cluster_name}-readonly-role"
#   max_session_duration = 3600

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect    = "Allow"
#         Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root" }
#         Action    = "sts:AssumeRole"
#       }
#     ]
#   })
# }

# # Allow both roles to run aws eks update-kubeconfig
# resource "aws_iam_policy" "eks_describe_cluster" {
#   name = "${var.cluster_name}-describe-cluster"
#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [{
#       Effect   = "Allow"
#       Action   = ["eks:DescribeCluster"]
#       Resource = [module.eks.cluster_arn]
#     }]
#   })
# }

# resource "aws_iam_role_policy_attachment" "eksadmin_describe" {
#   role       = aws_iam_role.eksadmin.name
#   policy_arn = aws_iam_policy.eks_describe_cluster.arn
# }

# resource "aws_iam_role_policy_attachment" "eksreadonly_describe" {
#   role       = aws_iam_role.eksreadonly.name
#   policy_arn = aws_iam_policy.eks_describe_cluster.arn
# }