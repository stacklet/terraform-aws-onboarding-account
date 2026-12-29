# Terraform module for AWS accounts onboarding into Stacklet

This modules creates IAM roles and resources needed by Stacklet to operate on
an AWS account.

To use this module:

```terraform
module "account" {
    source = "stacklet/onboarding-account/aws"
    version = "0.2.0"
    
    resource_prefix = "<PREFIX>"
    regions         = ["<REGION-1>", "<REGION-2>"]

    stacklet_external_id        = "<EXTERNAL_ID>"
    stacklet_assetdb_role_arn   = "<ASSETDB_ROLE_ARN>"
    stacklet_execution_role_arn = "<EXECUTION_ROLE_ARN>"
    stacklet_account_id         = "<STACKLET_ACCOUNT_ID>"
}
```

where values for the `stacklet_` prefixed variables are provided by Stacklet.

### AssumeRole chaining

When Stacklet reaches the account through customer-owned access roles (see
"AWS Access Roles" in the Stacklet documentation), pass the access role ARNs in
place of the Stacklet role ARNs:

- `stacklet_assetdb_role_arn` and `stacklet_execution_role_arn` take the read
  only access role.
- `stacklet_remediation_role_arn` optionally takes the remediation access role.
  Stacklet goes through it for policies that have actions. Leave it unset to
  allow only read only policies.

`stacklet_account_id` stays the Stacklet account ID.

```terraform
module "account" {
    source = "stacklet/onboarding-account/aws"
    version = "0.2.0"

    resource_prefix = "<PREFIX>"
    regions         = ["<REGION-1>", "<REGION-2>"]

    stacklet_external_id          = "<EXTERNAL_ID>"
    stacklet_assetdb_role_arn     = "<READ_ONLY_ACCESS_ROLE_ARN>"
    stacklet_execution_role_arn   = "<READ_ONLY_ACCESS_ROLE_ARN>"
    stacklet_remediation_role_arn = "<REMEDIATION_ACCESS_ROLE_ARN>"
    stacklet_account_id           = "<STACKLET_ACCOUNT_ID>"
}
```


### EKS clusters

Set `eks_access = true` to let Stacklet into the account's EKS clusters. For each
cluster in `regions`, the module adds an access entry for the discover role and each
execution role, with `AmazonEKSAdminViewPolicy` across the cluster. That policy
reads every resource type Stacklet collects, secrets and RBAC objects included.
Stacklet reaches a cluster as the same roles it reaches the account as, so no other
role or trust is needed.

Reading secrets returns their values, service account tokens included, and a token
acts with its service account's permissions. Stacklet stores only secret metadata.

```terraform
module "account" {
    source = "stacklet/onboarding-account/aws"
    version = "0.3.0"

    # ... as above ...

    eks_access = true
}
```

- Clusters must use the `API` or `API_AND_CONFIG_MAP` authentication mode. Clusters
  on `CONFIG_MAP` are skipped.
- Clusters are found when Terraform plans, so every apply also covers clusters
  created since the last one. Re-apply after creating a cluster.
- A role can have only one access entry on a cluster. Remove entries for these roles
  that were made by hand or with CloudFormation before turning `eks_access` on, or
  the apply fails.
- For policies with actions, set `eks_execution_kubernetes_groups` to Kubernetes
  groups of their own, and bind those groups to the permissions the actions need.
  Every `execution_extra_roles` role is put in them; the discover and default
  execution roles stay read only.
- To grant a single cluster without Terraform, see the CloudFormation template in
  Stacklet's guide to connecting EKS.

## Versioning

This module is published to the [Terraform Registry](https://registry.terraform.io/modules/stacklet/onboarding-account/aws).
Set `source` to the registry address and pin `version` to a release.

`version` takes the usual constraint syntax. This module is pre-1.0, and on a
0.x line a minor release is where it ships breaking changes, so pin at the
patch level: `~> 0.2.0` accepts `0.2.1` and later patches and holds at `0.3.0`.
Read the release notes before moving to a new minor.

## Migrating to 0.2.0

0.2.0 requires `stacklet_account_id`, the account that receives forwarded
events. 0.1.x worked it out from `stacklet_assetdb_role_arn` instead. Stacklet
provides the value, and a plan fails until the input is set. The break lands in
a minor because this module is pre-1.0.

`stacklet_remediation_role_arn` is new and optional. Set it to the remediation
access role to let Stacklet run policies with actions through AssumeRole
chaining. Leaving it unset keeps the execution roles read only.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.14.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.2 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.2 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_event_rule.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_rule) | resource |
| [aws_cloudwatch_event_target.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_event_target) | resource |
| [aws_eks_access_entry.stacklet](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_access_entry) | resource |
| [aws_eks_access_policy_association.stacklet_read](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eks_access_policy_association) | resource |
| [aws_iam_policy.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.discover](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.execution_extra](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.discover_describe_augments](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.execution_describe_augments](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.execution_extra](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.execution_extra_describe_augments](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachments_exclusive.discover](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.execution_extra](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_eks_cluster.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_cluster) | data source |
| [aws_eks_clusters.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/eks_clusters) | data source |
| [aws_iam_policy.readonly_access](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy) | data source |
| [aws_iam_policy_document.describe_augments](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.discover_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.execution_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.execution_extra](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.forward](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.forward_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_eks_access"></a> [eks\_access](#input\_eks\_access) | Give Stacklet's roles read access to every EKS cluster in `regions`, through an<br/>access entry for each role on each cluster.<br/><br/>Clusters on the `CONFIG_MAP` authentication mode are skipped. Clusters are found<br/>when Terraform plans, so each apply also covers clusters created since the last. | `bool` | `false` | no |
| <a name="input_eks_execution_kubernetes_groups"></a> [eks\_execution\_kubernetes\_groups](#input\_eks\_execution\_kubernetes\_groups) | Kubernetes groups to put every `execution_extra_roles` role in, on every cluster<br/>`eks_access` covers. The discover and default execution roles stay read only.<br/><br/>Bind these groups to the permissions policies with actions need, using groups of<br/>their own rather than ones already bound to admin roles. Leave empty to keep<br/>policies read only. | `list(string)` | `[]` | no |
| <a name="input_execution_extra_roles"></a> [execution\_extra\_roles](#input\_execution\_extra\_roles) | Additional roles to grant to Stacklet for policies execution.<br/><br/>If provided, this must be a map from the role name (which gets the prefix<br/>prepended) and a list of permissions to grant to the role in addition to the<br/>default read-only permissions. | `map(list(string))` | `{}` | no |
| <a name="input_iam_path"></a> [iam\_path](#input\_iam\_path) | A path for created IAM roles. If set, it must include leading and trailing slashes. | `string` | `"/"` | no |
| <a name="input_regions"></a> [regions](#input\_regions) | Regions in which resources should be created. | `list(string)` | n/a | yes |
| <a name="input_resource_prefix"></a> [resource\_prefix](#input\_resource\_prefix) | An arbitrary prefix prepended to names of created resources. | `string` | n/a | yes |
| <a name="input_stacklet_account_id"></a> [stacklet\_account\_id](#input\_stacklet\_account\_id) | ID of the Stacklet account, which receives forwarded events - Provided by Stacklet. | `string` | n/a | yes |
| <a name="input_stacklet_assetdb_role_arn"></a> [stacklet\_assetdb\_role\_arn](#input\_stacklet\_assetdb\_role\_arn) | ARN for the role used by AssetDB - Provided by Stacklet. | `string` | n/a | yes |
| <a name="input_stacklet_execution_role_arn"></a> [stacklet\_execution\_role\_arn](#input\_stacklet\_execution\_role\_arn) | ARN for the role used by policies Execution - Provided by Stacklet. | `string` | n/a | yes |
| <a name="input_stacklet_external_id"></a> [stacklet\_external\_id](#input\_stacklet\_external\_id) | ID of the Stacklet deployment to restrict what can assume the roles - Provided by Stacklet. | `string` | n/a | yes |
| <a name="input_stacklet_remediation_role_arn"></a> [stacklet\_remediation\_role\_arn](#input\_stacklet\_remediation\_role\_arn) | ARN for an additional role allowed to assume the policy execution roles.<br/><br/>Only used with AssumeRole chaining, to allow remediation. Set it to the remediation<br/>access role, which Stacklet goes through for policies that have actions. Leave it<br/>unset to allow only read only policies. | `string` | `null` | no |
| <a name="input_stacklet_target_event_bus_name"></a> [stacklet\_target\_event\_bus\_name](#input\_stacklet\_target\_event\_bus\_name) | Target event bus for event forwarding - Provided by Stacklet. | `string` | `"default"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_discover_role"></a> [discover\_role](#output\_discover\_role) | ARN for the resource-discovery role assumed by Stacklet AssetDB. |
| <a name="output_eks_clusters"></a> [eks\_clusters](#output\_eks\_clusters) | EKS clusters Stacklet's roles were given access to, by region. |
| <a name="output_execution_extra_roles"></a> [execution\_extra\_roles](#output\_execution\_extra\_roles) | ARNs for extra policy-execution roles assumed by Stacklet Execution. |
| <a name="output_execution_role"></a> [execution\_role](#output\_execution\_role) | ARN for the default policy-execution role assumed by Stacklet Execution. |
| <a name="output_forward_role"></a> [forward\_role](#output\_forward\_role) | ARN for the role used to forward cloud events to Stacklet.<br/><br/>Only created when target account is different from the current one. |
<!-- END_TF_DOCS -->
