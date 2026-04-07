locals {
  name_prefix = "${var.prefix}-${var.environment}"
  vpc_id      = data.terraform_remote_state.networking.outputs.vpc_id
  private_subs = data.terraform_remote_state.networking.outputs.private_subnet_ids
}

# 1. Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name        = "${local.name_prefix}-rds-sg"
  description = "Allow Postgres traffic from VPC"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [data.terraform_remote_state.networking.outputs.vpc_cidr_block]
  }
}

# 2. DB Subnet Group (Tells RDS which subnets to use)
resource "aws_db_subnet_group" "main" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = local.private_subs
}

# Specific Subnet Group for Redis
resource "aws_elasticache_subnet_group" "redis_subnets" {
  name       = "${local.name_prefix}-redis-subnet-group"
  subnet_ids = local.private_subs
}


# 3. RDS PostgreSQL Instance
resource "aws_db_instance" "postgres" {
  identifier             = "${local.name_prefix}-db"
  allocated_storage      = 20
  engine                 = "postgres"
  engine_version         = "15" # Consistent with your previous lab [cite: 4]
  instance_class         = "db.t3.micro" # Standard lab size [cite: 4]
  db_name                = "formbricks"
  username               = "formbricks"
  password               = "VerySecurePassword123!" # In real life, use a Secret!
  parameter_group_name   = "default.postgres15"
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot    = true
  publicly_accessible    = false
}



# 4. Redis (Smallest possible Elasticache for Formbricks 4.0+)

resource "aws_elasticache_subnet_group" "redis_subnets" {
  name       = "${local.name_prefix}-redis-subnet-group"
  subnet_ids = local.private_subs
}

# Then ensure your cluster looks like this:
resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "${local.name_prefix}-redis"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  port                 = 6379
  
  # This points to the block above
  subnet_group_name    = aws_elasticache_subnet_group.redis_subnets.name 
  security_group_ids   = [aws_security_group.rds_sg.id]

  depends_on = [aws_elasticache_subnet_group.redis_subnets]
}
