output "dev_view_access_key" {
  value     = aws_iam_access_key.dev_view.id
  sensitive = true
}

output "dev_view_secret_key" {
  value     = aws_iam_access_key.dev_view.secret
  sensitive = true
}

output "dev_view_password" {
  value     = aws_iam_user_login_profile.dev_view.password
  sensitive = true
}
