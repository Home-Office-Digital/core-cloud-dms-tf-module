mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111111111111"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name                     = "systems-register-test"
  kms_key_arn              = "arn:aws:kms:eu-west-2:111111111111:key/00000000-0000-0000-0000-000000000000"
  vpc_id                   = "vpc-00000000000000000"
  subnet_ids               = ["subnet-aaaaaaaaaaaaaaaaa", "subnet-bbbbbbbbbbbbbbbbb"]
  source_cidr_blocks       = ["10.250.24.0/21"]
  target_security_group_id = "sg-00000000000000000"
  source_database_name     = "systemregister"
  target_database_name     = "systemregister"
  source_secret_arn        = "arn:aws:secretsmanager:eu-west-2:111111111111:secret:dms-source-AbCdEf"
  target_secret_arn        = "arn:aws:secretsmanager:eu-west-2:111111111111:secret:dms-target-GhIjKl"
  ca_certificate_pem       = "-----BEGIN CERTIFICATE-----\nMIIBtest\n-----END CERTIFICATE-----\n"
  include_schemas          = ["eventstore"]

  tags = {
    cost-centre      = "CC1001"
    account-code     = "AC2002"
    portfolio-id     = "CTO"
    project-id       = "CC"
    service-id       = "dms"
    environment-type = "notprod"
    owner-business   = "owner@example.com"
    budget-holder    = "budget@example.com"
  }
}

run "rejects_invalid_name" {
  command = plan

  variables {
    name = "Systems_Register"
  }

  expect_failures = [var.name]
}

run "rejects_non_kms_arn" {
  command = plan

  variables {
    kms_key_arn = "alias/aws/dms"
  }

  expect_failures = [var.kms_key_arn]
}

run "rejects_single_subnet" {
  command = plan

  variables {
    subnet_ids = ["subnet-aaaaaaaaaaaaaaaaa"]
  }

  expect_failures = [var.subnet_ids]
}

run "rejects_open_source_cidr" {
  command = plan

  variables {
    source_cidr_blocks = ["0.0.0.0/0"]
  }

  expect_failures = [var.source_cidr_blocks]
}

run "rejects_open_aws_service_cidr" {
  command = plan

  variables {
    aws_service_cidr_blocks = ["0.0.0.0/0"]
  }

  expect_failures = [var.aws_service_cidr_blocks]
}

run "requires_a_schema" {
  command = plan

  variables {
    include_schemas = []
  }

  expect_failures = [var.include_schemas]
}

run "rejects_wildcard_characters_in_schema_names" {
  command = plan

  variables {
    include_schemas = ["app_core"]
  }

  expect_failures = [var.include_schemas]
}

run "rejects_reserved_sg_prefix" {
  command = plan

  variables {
    name = "sg-test"
  }

  expect_failures = [var.name]
}

run "rejects_a_non_pem_certificate" {
  command = plan

  variables {
    ca_certificate_pem = "not a certificate"
  }

  expect_failures = [var.ca_certificate_pem]
}

run "rejects_a_non_policy_boundary_arn" {
  command = plan

  variables {
    permissions_boundary_arn = "tenant-boundary"
  }

  expect_failures = [var.permissions_boundary_arn]
}


run "rejects_an_invalid_instance_class" {
  command = plan

  variables {
    instance_class = "t3.medium"
  }

  expect_failures = [var.instance_class]
}

run "rejects_too_little_storage" {
  command = plan

  variables {
    allocated_storage = 2
  }

  expect_failures = [var.allocated_storage]
}

run "rejects_an_oversized_inline_lob_limit" {
  command = plan

  variables {
    inline_lob_max_size = 102401
  }

  expect_failures = [var.inline_lob_max_size]
}
