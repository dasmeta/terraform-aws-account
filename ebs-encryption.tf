# EBS encryption by default for the account in the provider's Region.
# Only volumes and snapshot copies created afterwards are affected; existing
# unencrypted volumes must be replaced separately.
resource "aws_ebs_encryption_by_default" "this" {
  count = var.ebs_encryption_by_default.enabled ? 1 : 0

  enabled = true
}

# Optional customer managed default key. When unset, AWS uses the AWS managed
# aws/ebs key, which needs no extra KMS grants for Auto Scaling, EKS node
# groups, Karpenter or the EBS CSI driver.
resource "aws_ebs_default_kms_key" "this" {
  count = var.ebs_encryption_by_default.enabled && var.ebs_encryption_by_default.kms_key_arn != null ? 1 : 0

  key_arn = var.ebs_encryption_by_default.kms_key_arn

  depends_on = [aws_ebs_encryption_by_default.this]
}
