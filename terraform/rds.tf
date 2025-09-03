resource "aws_db_subnet_group" "postgres" {
  name       = "postgres-subnet-group"
  subnet_ids = [aws_subnet.private[0].id, aws_subnet.private[1].id] 

  tags = {
    Name = "Postgres DB Subnet Group"
  }
}

resource "aws_security_group" "postgres" {
  name        = "postgres-sg"
  description = "Allow PostgreSQL access from Beanstalk"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow PostgreSQL from Beanstalk instances"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.eb_ec2.id] 
  }
   

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Postgres Security Group"
  }
}

resource "aws_db_instance" "postgres" {
  identifier             = "my-postgres-db"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  max_allocated_storage  = 20 
  engine                 = "postgres"
  engine_version         = "17.2"
  username               = var.db_admin_username
  password               = var.db_admin_password
  port                   = 5432
  db_name                = "mydb"
  
  db_subnet_group_name   = aws_db_subnet_group.postgres.name
  vpc_security_group_ids = [aws_security_group.postgres.id]
  publicly_accessible    = false 

  skip_final_snapshot    = true  
  storage_encrypted      = true  
  multi_az               = false 

  backup_retention_period = 0      
  backup_window           = "03:00-04:00" 
  maintenance_window      = "sun:04:00-sun:05:00"

  tags = {
    Environment = "dev"
  }
}


