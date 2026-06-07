output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "region" {
  value = var.region
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "assets_bucket_name" {
  value = module.s3_lambda.bucket_name
}

output "dev_view_access_key" {
  value     = module.iam.dev_view_access_key
  sensitive = true
}

output "dev_view_secret_key" {
  value     = module.iam.dev_view_secret_key
  sensitive = true
}

output "dev_view_password" {
  value     = module.iam.dev_view_password
  sensitive = true
}
