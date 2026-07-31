data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition

  kms_statements = concat(
    [
      {
        sid            = "EnableRootAccountPolicyManagement"
        effect         = "Allow"
        principal_type = "AWS"
        identifiers    = ["arn:${local.partition}:iam::${local.account_id}:root"]
        actions        = ["kms:*"]
        resources      = ["*"]
        condition      = null
      }
    ],
    length(var.key_admin_arns) > 0 ? [
      {
        sid            = "AllowKeyAdministration"
        effect         = "Allow"
        principal_type = "AWS"
        identifiers    = var.key_admin_arns
        actions = [
          "kms:Create*", "kms:Describe*", "kms:Enable*", "kms:List*", "kms:Put*",
          "kms:Update*", "kms:Revoke*", "kms:Disable*", "kms:Get*", "kms:Delete*",
          "kms:TagResource", "kms:UntagResource", "kms:ScheduleKeyDeletion",
          "kms:CancelKeyDeletion", "kms:RotateKeyOnDemand",
        ]
        resources = ["*"]
        condition = null
      }
    ] : [],
    length(var.key_usage_arns) > 0 ? [
      {
        sid            = "AllowKeyUsageForAuthorizedRoles"
        effect         = "Allow"
        principal_type = "AWS"
        identifiers    = var.key_usage_arns
        actions        = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
        resources      = ["*"]
        condition      = null
      }
    ] : [],
    length(var.key_service_principals) > 0 ? [
      {
        sid            = "AllowAWSServicePrincipalsToUseKey"
        effect         = "Allow"
        principal_type = "Service"
        identifiers    = var.key_service_principals
        actions        = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey", "kms:CreateGrant"]
        resources      = ["*"]
        condition = {
          test     = "StringEquals"
          variable = "kms:CallerAccount"
          values   = [local.account_id]
        }
      }
    ] : [],
  )
}

data "aws_iam_policy_document" "key_policy" {
  dynamic "statement" {
    for_each = local.kms_statements

    content {
      sid       = statement.value.sid
      effect    = statement.value.effect
      actions   = statement.value.actions
      resources = statement.value.resources

      principals {
        type        = statement.value.principal_type
        identifiers = statement.value.identifiers
      }

      dynamic "condition" {
        for_each = statement.value.condition != null ? [statement.value.condition] : []
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

resource "aws_kms_key" "this" {
  description              = var.description
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = var.enable_key_rotation
  deletion_window_in_days  = var.deletion_window_in_days
  policy                   = data.aws_iam_policy_document.key_policy.json

  tags = merge(
    var.tags,
    {
      Name               = var.name
      ManagedBy          = "terraform"
      DataClassification = lookup(var.tags, "data-classification", "confidential")
    }
  )
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.name}"
  target_key_id = aws_kms_key.this.key_id
}