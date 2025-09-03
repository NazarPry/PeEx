resource "aws_s3_bucket" "beanstalk_bucket" {
  bucket = "provecodeback1"
}

resource "aws_s3_object" "beanstalk_zip" {
  bucket = aws_s3_bucket.beanstalk_bucket.bucket
  key    = "app.zip"
  source = "app.zip"
  acl    = "private"
}

resource "aws_elastic_beanstalk_application" "java_app" {
  name        = "my-java-app"
  description = "Spring Boot application deployed via Elastic Beanstalk"
}

resource "aws_elastic_beanstalk_environment" "java_env" {
  name                = "provecode123"
  application         = aws_elastic_beanstalk_application.java_app.name
  solution_stack_name = "64bit Amazon Linux 2023 v4.5.1 running Corretto 21"

  version_label = aws_elastic_beanstalk_application_version.default.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro" # або який тобі потрібен
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "SecurityGroups"
    value     = aws_security_group.eb_ec2.id
  }  

  # ===== VPC Configuration =====
  setting {
    namespace = "aws:ec2:vpc"
    name      = "VPCId"
    value     = aws_vpc.main.id
  }
  
  setting {
    namespace = "aws:ec2:vpc"
    name      = "Subnets"
    value     = join(",", aws_subnet.private[*].id)  # Інстанси у приватних підмережах
  }

  setting {
    namespace = "aws:ec2:vpc"
    name      = "ELBSubnets"
    value     = join(",", aws_subnet.public[*].id)  # Load Balancer у публічних підмережах
  }

  # ===== Load Balancer (ALB) =====
  setting {
    namespace = "aws:elbv2:loadbalancer"
    name      = "LoadBalancerType"
    value     = "application"
  }

  # ===== Environment Variables (для підключення до RDS) =====

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "PORT"
    value     = "8080"
  }
    
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_URL"
    value     = "${aws_db_instance.postgres.endpoint}/mydb"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "SPRING_PROFILES_ACTIVE"
    value     = "prod"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_LOGIN"
    value     = var.db_admin_username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = var.db_admin_password  
  }


  # ===== Auto Scaling =====
  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MinSize"
    value     = "1"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MaxSize"
    value     = "1"
  }

  # ===== Security =====
  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = "elastic-beanstalk-ec2-role"  # Повинен існувати
  }

  

  depends_on = [
    aws_db_instance.postgres,
    aws_nat_gateway.nat  # Чекаємо, доки NAT стане доступним
  ]
}

# Дозволити доступ від ALB до інстансів у приватних підмережах
#resource "aws_security_group_rule" "alb_to_ec2" {
#  type              = "ingress"
#  from_port         = 8080  
#  to_port           = 8080
#  protocol          = "tcp"
#  security_group_id = aws_security_group.eb_ec2.id
#  source_security_group_id = aws_security_group.alb.id
#}

# Security Group для інстансів EB
resource "aws_security_group" "eb_ec2" {
  vpc_id = aws_vpc.main.id
  name   = "eb-ec2-sg"

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Security Group для ALB
resource "aws_security_group" "alb" {
  vpc_id = aws_vpc.main.id
  name   = "eb-alb-sg"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_elastic_beanstalk_application_version" "default" {
  name        = "v1.0"
  application = aws_elastic_beanstalk_application.java_app.name
  bucket      = aws_s3_bucket.beanstalk_bucket.bucket
  key         = aws_s3_object.beanstalk_zip.key
}