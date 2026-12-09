module "full" {
  source = "../.."

  namespace = "oe"
  stage     = "prod"
  name      = "redis"
}

module "partial" {
  source = "../.."

  context = {
    namespace = "oe"
    stage     = "prod"
  }
  name = "redis"
}

module "null_context" {
  source = "../.."

  context = null
  name    = "redis"
}

output "full_id" {
  value = module.full.id
}

output "partial_id" {
  value = module.partial.id
}

output "null_id" {
  value = module.null_context.id
}

output "partial_context_keys" {
  value = length(keys(module.partial.context))
}
