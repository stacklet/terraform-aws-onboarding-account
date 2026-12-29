# Access entries that let Stacklet's roles into the account's EKS clusters: the
# discover role for inventory, the execution roles for policies. Each gets read
# access to the whole cluster; execution roles can also be put in Kubernetes groups
# the customer binds to write permissions, for policies with actions.
#
# Clusters are found at apply time, so a cluster created later needs a re-apply.

locals {
  eks_regions = var.eks_access ? toset(var.regions) : toset([])

  # Every role Stacklet reaches a cluster as, with the Kubernetes groups it's put in.
  eks_principals = merge(
    { discover = { arn = aws_iam_role.discover.arn, groups = [] } },
    { execution = { arn = aws_iam_role.execution.arn, groups = var.eks_execution_kubernetes_groups } },
    {
      for name, role in aws_iam_role.execution_extra :
      "execution-${name}" => { arn = role.arn, groups = var.eks_execution_kubernetes_groups }
    },
  )

  eks_access_entries = {
    for pair in setproduct(
      flatten([
        for region, clusters in data.aws_eks_clusters.this :
        [for name in clusters.names : { region = region, cluster = name }]
      ]),
      keys(local.eks_principals),
    ) :
    "${pair[0].region}/${pair[0].cluster}/${pair[1]}" => merge(pair[0], local.eks_principals[pair[1]])
  }
}

data "aws_eks_clusters" "this" {
  for_each = local.eks_regions

  region = each.key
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
  # Reads every resource type Stacklet collects, secrets and RBAC objects included,
  # with no write access. AmazonEKSViewPolicy misses nodes, persistent volumes,
  # secrets, RBAC and CRDs.
  policy_arn = "arn:${data.aws_partition.current.partition}:eks::aws:cluster-access-policy/AmazonEKSAdminViewPolicy"

  access_scope {
    type = "cluster"
  }
}
