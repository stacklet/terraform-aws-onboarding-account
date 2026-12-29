output "discover_role" {
  description = "ARN for the resource-discovery role assumed by Stacklet AssetDB."
  value       = aws_iam_role.discover.arn
}

output "forward_role" {
  description = <<EOT
ARN for the role used to forward cloud events to Stacklet.

Only created when target account is different from the current one.
EOT
  value       = length(aws_iam_role.forward) > 0 ? aws_iam_role.forward[0].arn : null
}

output "execution_role" {
  description = "ARN for the default policy-execution role assumed by Stacklet Execution."
  value       = aws_iam_role.execution.arn
}

output "execution_extra_roles" {
  description = "ARNs for extra policy-execution roles assumed by Stacklet Execution."
  value       = length(aws_iam_role.execution_extra) > 0 ? [for r in aws_iam_role.execution_extra : r.arn] : null
}

output "eks_clusters" {
  description = "EKS clusters Stacklet's roles were given access to, by region."
  value = {
    for region in local.eks_regions : region => sort([
      for c in values(local.eks_clusters) : c.cluster if c.region == region
    ])
  }
}
