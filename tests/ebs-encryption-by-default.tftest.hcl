mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "444455556666"
      arn        = "arn:aws:iam::444455556666:root"
    }
  }

  mock_data "aws_organizations_organization" {
    defaults = {
      master_account_id = "111122223333"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

mock_provider "aws" {
  alias = "virginia"
}

run "disabled_by_default" {
  command = plan

  assert {
    condition     = length(aws_ebs_encryption_by_default.this) == 0 && length(aws_ebs_default_kms_key.this) == 0
    error_message = "EBS encryption by default must not be managed unless enabled."
  }
}

run "enabled_with_aws_managed_key" {
  command = plan

  variables {
    ebs_encryption_by_default = {
      enabled = true
    }
  }

  assert {
    condition     = length(aws_ebs_encryption_by_default.this) == 1 && aws_ebs_encryption_by_default.this[0].enabled
    error_message = "EBS encryption by default must be enabled."
  }

  assert {
    condition     = length(aws_ebs_default_kms_key.this) == 0
    error_message = "No default KMS key may be set when kms_key_arn is null."
  }
}

run "enabled_with_customer_managed_key" {
  command = plan

  variables {
    ebs_encryption_by_default = {
      enabled     = true
      kms_key_arn = "arn:aws:kms:eu-central-1:444455556666:key/11111111-2222-3333-4444-555555555555"
    }
  }

  assert {
    condition     = length(aws_ebs_default_kms_key.this) == 1 && aws_ebs_default_kms_key.this[0].key_arn == "arn:aws:kms:eu-central-1:444455556666:key/11111111-2222-3333-4444-555555555555"
    error_message = "The customer managed key must be set as the EBS default key."
  }
}

run "key_ignored_when_disabled" {
  command = plan

  variables {
    ebs_encryption_by_default = {
      enabled     = false
      kms_key_arn = "arn:aws:kms:eu-central-1:444455556666:key/11111111-2222-3333-4444-555555555555"
    }
  }

  assert {
    condition     = length(aws_ebs_encryption_by_default.this) == 0 && length(aws_ebs_default_kms_key.this) == 0
    error_message = "Nothing may be managed while disabled."
  }
}
