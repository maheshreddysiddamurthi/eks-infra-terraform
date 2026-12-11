# module "eks" {
#   source  = "terraform-aws-modules/eks/aws"
#   version = "~> 20.31"

#   cluster_name    = var.cluster_name
#   cluster_version = var.cluster_version

#   vpc_id     = module.vpc.vpc_id
#   subnet_ids = module.vpc.private_subnets

#   cluster_endpoint_public_access  = true
#   cluster_endpoint_private_access = true

#   # Control Plane Audit Logging (7-day retention saves CloudWatch storage cost)
#   cluster_enabled_log_types              = ["api", "audit", "authenticator"]
#   cloudwatch_log_group_retention_in_days = 7

#   # Encrypt Kubernetes Secrets at rest with KMS (7-day minimum deletion window on destroy)
#   create_kms_key                  = true
#   enable_kms_key_rotation         = true
#   kms_key_deletion_window_in_days = 7
#   cluster_encryption_config = {
#     resources = ["secrets"]
#   }

#   # Core EKS Add-ons
#   cluster_addons = {
#     vpc-cni = {
#       before_compute = true
#       most_recent    = true
#       configuration_values = jsonencode({
#         enableNetworkPolicy = "true"
#       })
#     }
#     eks-pod-identity-agent = {
#       before_compute = true
#       most_recent    = true
#     }
#     kube-proxy = {
#       before_compute = true
#       most_recent    = true
#     }
#     coredns = {
#       most_recent = true
#     }
#   }

#   # Modern EKS Access Entries (Replaces legacy aws-auth ConfigMap)
#   authentication_mode                      = "API"
#   enable_cluster_creator_admin_permissions = true

#   access_entries = {
#     eksadmin = {
#       principal_arn = aws_iam_role.eksadmin.arn

#       policy_associations = {
#         admin = {
#           policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
#           access_scope = {
#             type = "cluster"
#           }
#         }
#       }
#     }

#     eksreadonly = {
#       principal_arn = aws_iam_role.eksreadonly.arn

#       policy_associations = {
#         view = {
#           policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
#           access_scope = {
#             type = "cluster"
#           }
#         }
#       }
#     }
#   }

#   # Graviton (ARM64) On-Demand System Node (~20% cheaper than x86 t3.medium; full ARM64 add-on support)
#   eks_managed_node_groups = {
#     system = {
#       ami_type       = "AL2023_ARM_64_STANDARD"
#       instance_types = ["t4g.medium"] # Use ["m7g.large"] x 2 in real production for multi-AZ HA

#       min_size     = 1
#       max_size     = 2
#       desired_size = 1

#       labels = {
#         role = "system"
#       }

#       # Prevents regular application pods from using leftover space on system nodes
#       taints = {
#         addons = {
#           key    = "CriticalAddonsOnly"
#           value  = "true"
#           effect = "NO_SCHEDULE"
#         }
#       }
#     }
#   }

#   # Tag node security group for Karpenter discovery
#   node_security_group_tags = {
#     "karpenter.sh/discovery" = var.cluster_name
#   }
# }
