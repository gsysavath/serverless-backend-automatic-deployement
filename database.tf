resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier     = "aurora-cluster"
  engine                 = "aurora-mysql"
  engine_version         = "8.0.mysql_aurora.3.10.0"
  master_username        = var.rds_creds.username
  master_password        = var.rds_creds.password
  db_subnet_group_name   = aws_db_subnet_group.secure-subnet-group.name
  vpc_security_group_ids = [aws_security_group.db-sg]
  storage_encrypted      = true
  skip_final_snapshot    = true
  apply_immediately      = true

  serverlessv2_scaling_configuration {
    min_capacity = 0
    max_capacity = 4
  }
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier         = "aurora-instance"
  cluster_identifier = aws_rds_cluster.aurora_cluster.id
  engine             = aws_rds_cluster.aurora_cluster.engine
  engine_version     = aws_rds_cluster.aurora_cluster.engine_version
  instance_class     = "db.serverless"
}
