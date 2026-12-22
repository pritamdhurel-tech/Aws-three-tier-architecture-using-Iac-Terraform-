
# Database Subnet Groups.   -- so the db can choose its tp  from this pool
resource "aws_db_subnet_group" "dbSubnetGroup" {
    name = "${var.env}-db-subnet-group"

    subnet_ids = var.database_subnets_ids
    tags = {
      Name = "${var.env}-db-subnet-group"
    }
  
}

# Database block
resource "aws_db_instance" "primaryInstance" {
    identifier = "${var.env}-postgres-database"
    engine = "postgres"
    engine_version = var.engine_version
    instance_class = var.instance_class

    allocated_storage = 20
    storage_type = "gp3"
    storage_encrypted = true

    db_name = var.db_name
    username = var.db_username
    manage_master_user_password = true # RDS creates and stores the password in Secrets Manager

    db_subnet_group_name = aws_db_subnet_group.dbSubnetGroup.name
    vpc_security_group_ids = [var.database_tier_sg_id]
    publicly_accessible = false
    multi_az = true         # standby in the other AZ

    backup_retention_period = 1         # must be > 0 before it can add a read replica
    skip_final_snapshot = true          # learning only
    deletion_protection = false         # so terraform destroy works
    apply_immediately = true

    tags = {
      Name = "${var.env}-postgres-database"
    }
  
}

# replica block for now its not used as it cost.
# resource "aws_db_instance" "standbyInstance" {
#     identifier = "${var.env}-postgres-standby"
#     replicate_source_db = aws_db_instance.primaryInstance.identifier
#     instance_class = var.instance_class
#     db_subnet_group_name = aws_db_subnet_group.dbSubnetGroup.name
#     vpc_security_group_ids = [ var.database_tier_sg_id ]
#     publicly_accessible = false
#     skip_final_snapshot = true
  
# } ----- it is not used for now. 