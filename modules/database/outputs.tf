output "db_secret_arn" {
    description = "this is the secret of database arn."
    value = aws_db_instance.primaryInstance.master_user_secret[0].secret_arn
  
}

output "db_endpoint" {
    value = aws_db_instance.primaryInstance.address
    description = "this is the endpoint of database."
  
}

output "db_identifier" {
    value = aws_db_instance.primaryInstance.identifier
    description = "this is the identifier of database."
}