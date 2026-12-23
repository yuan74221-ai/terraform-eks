module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  version         = "21.31.0"
  name               = local.cluster_name
  kubernetes_version = var.kubernetes_version
  subnet_ids         = module.vpc.private_subnets

  enable_irsa = true

  # Without these add-ons nodes never become Ready (no CNI), so node group creation fails.
  addons = {
    vpc-cni = {
      before_compute = true
    }
    kube-proxy = {}
    coredns    = {}
  }

  tags = {
    cluster = "demo"
  }

  vpc_id = module.vpc.vpc_id

  endpoint_public_access = "true"

  enable_cluster_creator_admin_permissions = "true"

  access_entries = {
    devops_user = {
      principal_arn = "arn:aws:iam::960341592363:user/devops"
      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {type = "cluster"}
        }
      }
    }
  }

  eks_managed_node_groups = {

    node_group = {
      ami_type               = "AL2023_x86_64_STANDARD"
      instance_types         = ["t3.medium"]
      vpc_security_group_ids = [aws_security_group.all_worker_mgmt.id]

      min_size     = 2
      max_size     = 6
      desired_size = 2
    }
  }
}

