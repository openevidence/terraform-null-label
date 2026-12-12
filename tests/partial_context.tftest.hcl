run "partial_context_basic" {
  command = plan

  variables {
    context = {
      namespace    = "oe"
      stage        = "prod"
      short_region = "uc1"
    }
    name = "redis"
  }

  assert {
    condition     = output.id == "oe-prod-uc1-redis"
    error_message = "expected oe-prod-uc1-redis, got ${output.id}"
  }

  assert {
    condition     = output.enabled == true
    error_message = "expected enabled to default to true"
  }
}

run "null_attributes_use_defaults" {
  command = plan

  variables {
    context = {
      enabled        = null
      namespace      = "oe"
      stage          = "prod"
      attributes     = null
      tags           = null
      labels_as_tags = null
    }
    name = "redis"
  }

  assert {
    condition     = output.enabled == true
    error_message = "expected enabled = null to default to true"
  }

  assert {
    condition     = length(output.attributes) == 0
    error_message = "expected attributes = null to default to []"
  }

  assert {
    condition     = length(output.context.tags) == 0
    error_message = "expected tags = null to default to {}"
  }

  assert {
    condition     = output.context.labels_as_tags == toset(["default"])
    error_message = "expected labels_as_tags = null to take the default sentinel"
  }

  assert {
    condition     = output.tags["Name"] == "oe-prod-redis"
    error_message = "expected generated tags when labels_as_tags is null"
  }
}

run "empty_context" {
  command = plan

  variables {
    context = {}
    name    = "redis"
  }

  assert {
    condition     = output.id == "redis"
    error_message = "expected redis, got ${output.id}"
  }
}

run "null_context_matches_empty" {
  command = plan

  variables {
    context = null
    name    = "redis"
  }

  assert {
    condition     = output.id == run.empty_context.id
    error_message = "expected context = null id (${output.id}) to match context = {} id (${run.empty_context.id})"
  }
}

run "partial_context_output_is_complete" {
  command = plan

  variables {
    context = {
      namespace = "oe"
      stage     = "prod"
    }
    name = "redis"
  }

  assert {
    condition     = length(keys(output.context)) == 17
    error_message = "expected 17 keys in context output, got ${length(keys(output.context))}"
  }
}

run "extra_context_attribute_dropped" {
  command = plan

  variables {
    context = {
      environment = "uc1"
      stage       = "prod"
    }
  }

  assert {
    condition     = output.id == "prod"
    error_message = "expected prod, got ${output.id}"
  }
}

run "labels_as_tags_empty" {
  command = plan

  variables {
    context = {
      namespace      = "oe"
      stage          = "prod"
      labels_as_tags = []
    }
    name = "redis"
  }

  assert {
    condition     = length(output.tags) == 0
    error_message = "expected empty tags when labels_as_tags = []"
  }
}

run "labels_as_tags_omitted" {
  command = plan

  variables {
    context = {
      namespace = "oe"
      stage     = "prod"
    }
    name = "redis"
  }

  assert {
    condition     = output.tags["Namespace"] == "oe" && output.tags["Stage"] == "prod" && output.tags["Name"] == "oe-prod-redis"
    error_message = "expected all generated tags when labels_as_tags is omitted"
  }
}

run "descriptor_from_context" {
  command = plan

  variables {
    context = {
      namespace = "oe"
      stage     = "prod"
      descriptor_formats = {
        stack = {
          labels = ["namespace", "stage"]
          format = "%v/%v"
        }
      }
    }
  }

  assert {
    condition     = output.descriptors["stack"] == "oe/prod"
    error_message = "expected descriptor stack to be oe/prod, got ${output.descriptors["stack"]}"
  }
}

run "partial_context_tags_merge_with_var_tags" {
  command = plan

  variables {
    context = {
      namespace = "oe"
      stage     = "prod"
      tags = {
        a = "1"
      }
    }
    tags = {
      b = "2"
    }
  }

  assert {
    condition     = output.tags["a"] == "1" && output.tags["b"] == "2"
    error_message = "expected merged tags to contain both a=1 and b=2"
  }
}

run "apple_prod_full_context" {
  command = plan

  variables {
    context = {
      enabled             = true
      namespace           = "oe"
      tenant              = "apple"
      stage               = "prod"
      short_region        = "uc1"
      name                = null
      delimiter           = null
      attributes          = []
      additional_tag_map  = {}
      regex_replace_chars = null
      label_order         = ["namespace", "tenant", "stage", "short_region", "name", "attributes"]
      id_length_limit     = null
      label_key_case      = "lower"
      label_value_case    = null
      descriptor_formats  = {}
      labels_as_tags      = ["unset"]
      tags = {
        oe-data-classification = "restricted"
      }
    }
    name = "redis"
  }

  assert {
    condition     = output.id == "oe-apple-prod-uc1-redis"
    error_message = "expected oe-apple-prod-uc1-redis, got ${output.id}"
  }
}

run "apple_prod_partial_context" {
  command = plan

  variables {
    context = {
      namespace      = "oe"
      tenant         = "apple"
      stage          = "prod"
      short_region   = "uc1"
      label_order    = ["namespace", "tenant", "stage", "short_region", "name", "attributes"]
      label_key_case = "lower"
      tags = {
        oe-data-classification = "restricted"
      }
    }
    name = "redis"
  }

  assert {
    condition     = output.id == run.apple_prod_full_context.id
    error_message = "partial Apple-prod id (${output.id}) differs from full (${run.apple_prod_full_context.id})"
  }

  assert {
    condition     = output.tags == run.apple_prod_full_context.tags
    error_message = "partial Apple-prod tags differ from full"
  }
}

run "auth0_full_context" {
  command = plan

  variables {
    context = {
      enabled             = true
      namespace           = "oe"
      tenant              = "xyla"
      stage               = "prod"
      short_region        = "uc1"
      name                = null
      delimiter           = null
      attributes          = []
      tags                = {}
      additional_tag_map  = {}
      regex_replace_chars = null
      label_order         = []
      id_length_limit     = null
      label_key_case      = "lower"
      label_value_case    = "lower"
      descriptor_formats  = {}
      labels_as_tags      = ["unset"]
    }
    name = "auth0-pwd-hashes"
  }

  assert {
    condition     = output.id == "oe-prod-uc1-auth0-pwd-hashes"
    error_message = "expected oe-prod-uc1-auth0-pwd-hashes, got ${output.id}"
  }
}

run "auth0_partial_context" {
  command = plan

  variables {
    context = {
      namespace        = "oe"
      tenant           = "xyla"
      stage            = "prod"
      short_region     = "uc1"
      label_key_case   = "lower"
      label_value_case = "lower"
    }
    name = "auth0-pwd-hashes"
  }

  assert {
    condition     = output.id == run.auth0_full_context.id
    error_message = "partial auth0 id (${output.id}) differs from full (${run.auth0_full_context.id})"
  }

  assert {
    condition     = output.tags == run.auth0_full_context.tags
    error_message = "partial auth0 tags differ from full"
  }
}

run "invalid_label_key_case" {
  command = plan

  variables {
    context = {
      label_key_case = "camel"
    }
  }

  expect_failures = [
    var.context,
  ]
}
