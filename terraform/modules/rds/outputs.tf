output "mysql_host" {
  value = aws_db_instance.mysql.address
}

output "postgres_host" {
  value = aws_db_instance.postgres.address
}
