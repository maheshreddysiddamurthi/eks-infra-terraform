# # prod/karpenter.tf
# module "karpenter" {
#   source  = "terraform-aws-modules/eks/aws//modules/karpenter"
#   version = "~> 20.31"

#   cluster_name = module.eks.cluster_name

#   # Uses modern EKS Pod Identity instead of legacy IRSA
#   enable_pod_identity             = true
#   create_pod_identity_association = true

#   # Attach SSM policy to Karpenter nodes if you want Session Manager debugging without SSH
#   node_iam_role_additional_policies = {
#     AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
#   }
# }