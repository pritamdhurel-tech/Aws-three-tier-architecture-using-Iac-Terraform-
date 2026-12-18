output "alb_sg_id" {
    value = aws_security_group.my-Alb-Security-Group.id
    description = "This helps to transfer id from security module to others modules."
}

output "app_port" {
    value = var.app_port
    description = "This helps to transfer app port of alb to other modules such as for target group"
  
}

output "app_tier_sg_id" {
    value = aws_security_group.my-Instance-Security-Group.id
    description = "This helps to export app tier security ids."
  
}

output "database_tier_sg_id" {
    value = aws_security_group.my-Database-Security-Group.id
    description = "This helps to export database tier security ids."
  
}