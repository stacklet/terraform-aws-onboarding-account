# Access entries letting Stacklet's discover and execution roles read the account's EKS clusters.

locals {
  eks_regions = var.eks_access ? toset(var.regions) : toset([])

  # Every role Stacklet reaches a cluster as, with the Kubernetes groups it's put in. Only
  # the extra execution roles, which policies with actions run as, are put in groups.
  eks_principals = merge(
    {
      discover  = { arn = aws_iam_role.discover.arn, groups = [] }
      execution = { arn = aws_iam_role.execution.arn, groups = [] }
    },
    {
      for name, role in aws_iam_role.execution_extra :
      "execution-${name}" => { arn = role.arn, groups = var.eks_execution_kubernetes_groups }
    },
  )

  eks_discovered = {
    for c in flatten([
      for region, clusters in data.aws_eks_clusters.this :
      [for name in clusters.names : { region = region, cluster = name }]
    ]) : "${c.region}/${c.cluster}" => c
  }

  # A cluster still on CONFIG_MAP authentication refuses access entries, so it's left out
  # rather than failing every apply.
  eks_clusters = {
    for k, c in local.eks_discovered : k => c
    if data.aws_eks_cluster.this[k].access_config[0].authentication_mode != "CONFIG_MAP"
  }

  eks_access_entries = merge([
    for k, c in local.eks_clusters : {
      for name, principal in local.eks_principals : "${k}/${name}" => merge(c, principal)
    }
  ]...)
}

data "aws_eks_clusters" "this" {
  for_each = local.eks_regions

  region = each.key
}

data "aws_eks_cluster" "this" {
  for_each = local.eks_discovered

  region = each.value.region
  name   = each.value.cluster
}

resource "aws_eks_access_entry" "stacklet" {
  for_each = local.eks_access_entries

  region            = each.value.region
  cluster_name      = each.value.cluster
  principal_arn     = each.value.arn
  kubernetes_groups = each.value.groups
  type              = "STANDARD"
}

resource "aws_eks_access_policy_association" "stacklet_read" {
  for_each = local.eks_access_entries

  region        = each.value.region
  cluster_name  = each.value.cluster
  principal_arn = aws_eks_access_entry.stacklet[each.key].principal_arn
  # Reads every resource type Stacklet collects, secrets and RBAC objects included.
  # AmazonEKSViewPolicy misses nodes, persistent volumes, secrets, RBAC and CRDs.
  policy_arn = provider::aws::arn_build(
    data.aws_partition.current.partition,
    "eks",
    "",
    "aws",
    "cluster-access-policy/AmazonEKSAdminViewPolicy"
  )

  access_scope {
    type = "cluster"
  }
}
