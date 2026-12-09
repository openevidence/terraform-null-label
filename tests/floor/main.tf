module "full" {
  source = "../.."

  namespace = "oe"
  stage     = "prod"
  name      = "redis"
}

output "full_id" {
  value = module.full.id
}
