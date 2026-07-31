data "aws_caller_identity" "current" {}

resource "random_password" "this" {
  count            = var.generate_random_password ? 1 : 0
  length           = var.random_password_length
  special          = var.random_password_special
  override_special = var.random_password_override_special
}

resource "aws_secretsmanager_secret" "this" {
  count       = var.create_secret ? 1 : 0
  name        = var.secret_name
  description = var.secret_description
  kms_key_id  = var.kms_key_id

  tags = merge(
    var.tags,
    {
      "Name"               = var.secret_name
      "Module"             = "secrets-manager"
      "ManagedBy"          = "Terraform"
      "Company"            = "Deuna"
      "DataClassification" = lookup(var.tags, "DataClassification", "confidential")
    },
  )
}

resource "aws_secretsmanager_secret_version" "this" {
  count     = var.create_secret ? 1 : 0
  secret_id = aws_secretsmanager_secret.this[0].id
  secret_string = jsonencode({
    username = var.secret_username
    password = var.generate_random_password ? random_password.this[0].result : var.secret_password
    engine   = var.secret_engine
    dbname   = var.secret_dbname
  })

  lifecycle {
    ignore_changes = [
      secret_string,
    ]
  }
}

data "aws_iam_policy_document" "this" {
  count = var.create_secret ? 1 : 0

  # Statement condicional: solo se genera si hay ARNs autorizados.
  # Un statement con principals vacío produce MalformedPolicyDocument en el apply.
  dynamic "statement" {
    for_each = length(var.secret_access_arns) > 0 ? [1] : []
    content {
      sid    = "AllowSecretsManagerAccess"
      effect = "Allow"
      principals {
        type        = "AWS"
        identifiers = var.secret_access_arns
      }
      actions = [
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret",
      ]
      resources = ["*"]
    }
  }

  # Defensa fija: nadie fuera de la cuenta puede tocar el secreto.
  statement {
    sid    = "DenyAccessOutsideAccount"
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["secretsmanager:*"]
    resources = ["*"]
    condition {
      test     = "StringNotEquals"
      variable = "aws:PrincipalAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_secretsmanager_secret_policy" "this" {
  count      = var.create_secret ? 1 : 0
  secret_arn = aws_secretsmanager_secret.this[0].arn
  policy     = data.aws_iam_policy_document.this[0].json
}