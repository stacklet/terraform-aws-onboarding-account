variable "stacklet_assetdb_role_arn" {
  description = "ARN for the role used by AssetDB - Provided by Stacklet."
  type        = string
}

variable "stacklet_execution_role_arn" {
  description = "ARN for the role used by policies Execution - Provided by Stacklet."
  type        = string
}

variable "stacklet_remediation_role_arn" {
  description = <<-EOT
ARN for an additional role allowed to assume the policy execution roles.

Only used with AssumeRole chaining, to allow remediation. Set it to the remediation
access role, which Stacklet goes through for policies that have actions. Leave it
unset to allow only read only policies.
EOT
  type        = string
  default     = null
}

variable "stacklet_account_id" {
  description = "ID of the Stacklet account, which receives forwarded events - Provided by Stacklet."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.stacklet_account_id))
    error_message = "Stacklet account ID must be a 12-digit AWS account ID."
  }
}

variable "stacklet_target_event_bus_name" {
  description = "Target event bus for event forwarding - Provided by Stacklet."
  type        = string
  default     = "default"
}

variable "stacklet_external_id" {
  description = "ID of the Stacklet deployment to restrict what can assume the roles - Provided by Stacklet."
  type        = string
}

variable "regions" {
  description = "Regions in which resources should be created."
  type        = list(string)

  validation {
    condition     = length(var.regions) > 0
    error_message = "At least one region must be specified."
  }
}

variable "resource_prefix" {
  description = "An arbitrary prefix prepended to names of created resources."
  type        = string
}

variable "iam_path" {
  description = "A path for created IAM roles. If set, it must include leading and trailing slashes."
  type        = string
  default     = "/"

  validation {
    condition     = startswith(var.iam_path, "/") && endswith(var.iam_path, "/")
    error_message = "IAM path must include leading and trailing slashes."
  }
}

variable "execution_extra_roles" {
  description = <<-EOT
Additional roles to grant to Stacklet for policies execution.

If provided, this must be a map from the role name (which gets the prefix
prepended) and a list of permissions to grant to the role in addition to the
default read-only permissions.
EOT
  type        = map(list(string))
  default     = {}
}

variable "eks_access" {
  description = <<-EOT
Give Stacklet's roles read access to every EKS cluster in `regions`, through an
access entry for each role on each cluster.

Clusters on the `CONFIG_MAP` authentication mode are skipped. Clusters are found
when Terraform plans, so each apply also covers clusters created since the last.
EOT
  type        = bool
  default     = false
}

variable "eks_execution_kubernetes_groups" {
  description = <<-EOT
Kubernetes groups to put every `execution_extra_roles` role in, on every cluster
`eks_access` covers. The discover and default execution roles stay read only.

Bind these groups to the permissions policies with actions need, using groups of
their own rather than ones already bound to admin roles. Leave empty to keep
policies read only.
EOT
  type        = list(string)
  default     = []
}
