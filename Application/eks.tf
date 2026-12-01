terraform {
  backend "s3" {
  }
}

# prod/eks.tf
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.31"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # Keep public access enabled temporarily while bootstrapping; lock down to private/VPN later
  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true

  # Modern EKS Access Entries (replaces legacy aws-auth ConfigMap)
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true # Grants your GitHub Actions IAM role admin access
  access_entries = {
    eksadmin = {
      principal_arn = aws_iam_role.eksadmin.arn
      policy_associations = {
        admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }

    eksreadonly = {
      principal_arn = aws_iam_role.eksreadonly.arn
      policy_associations = {
        view = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  }

  # Enable Control Plane audit & authenticator logs to CloudWatch
  cluster_enabled_log_types = ["api", "audit", "authenticator"]

  # Core EKS Add-ons
  cluster_addons = {
    vpc-cni = {
      before_compute = true
      most_recent    = true
      configuration_values = jsonencode({
        enableNetworkPolicy = "true" # Enables native Kubernetes NetworkPolicies
      })
    }
    eks-pod-identity-agent = {
      before_compute = true
      most_recent    = true
    }
    kube-proxy = {
      before_compute = true
      most_recent    = true
    }
    coredns = {
      most_recent = true # Installed AFTER system nodes are Ready
    }
  }

  # Dedicated On-Demand System Node Group for CoreDNS, Karpenter, ArgoCD, ALB Controller
  eks_managed_node_groups = {
    system = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["m6i.large"]

      min_size     = 2
      max_size     = 3
      desired_size = 2

      labels = {
        role = "system"
      }
    }
  }

  # Tag the primary node security group so Karpenter EC2NodeClass can auto-discover it
  node_security_group_tags = {
    "karpenter.sh/discovery" = var.cluster_name
  }
}