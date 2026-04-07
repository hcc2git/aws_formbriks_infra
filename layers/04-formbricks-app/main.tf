# 1. CloudWatch Log Group
resource "aws_cloudwatch_log_group" "fb" {
  name              = "/ecs/${local.name_prefix}-logs"
  retention_in_days = 7
}

# 2. IAM Role for ECS
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "${local.name_prefix}-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# 3. ECS Task Definition
resource "aws_ecs_task_definition" "fb" {
  family                   = "${local.name_prefix}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 512
  memory                   = 1024
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "formbricks"
      image     = "formbricks/formbricks:latest"
      essential = true
      portMappings = [{ containerPort = 3000 }]
      environment = [
        { 
            name  = "DATABASE_URL", 
            value = "postgresql://formbricks:VerySecurePassword123!@${data.terraform_remote_state.data.outputs.rds_endpoint}/formbricks" 
        },
        { 
            name  = "REDIS_URL", 
            value = "redis://${data.terraform_remote_state.data.outputs.redis_endpoint}:6379" 
        },
        { name = "NEXTAUTH_SECRET", value = "hc-secret-123456789" },
        { name = "WEBAPP_URL", value = "http://${data.terraform_remote_state.compute.outputs.alb_dns_name}" }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.fb.name
          "awslogs-region"        = "eu-north-1"
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}

# 4. ECS Service
resource "aws_ecs_service" "fb" {
  name            = "${local.name_prefix}-service"
  cluster         = data.terraform_remote_state.compute.outputs.ecs_cluster_id
  task_definition = aws_ecs_task_definition.fb.arn
  desired_count   = 1
  launch_type     = "FARGATE"

  network_configuration {
    subnets         = data.terraform_remote_state.networking.outputs.private_subnet_ids
    security_groups = [aws_security_group.fb_task_sg.id]
  }

  load_balancer {
    target_group_arn = data.terraform_remote_state.compute.outputs.alb_target_group_arn
    container_name   = "formbricks"
    container_port   = 3000
  }
}

# 5. Security Group for the Container
resource "aws_security_group" "fb_task_sg" {
  name   = "${local.name_prefix}-task-sg"
  vpc_id = data.terraform_remote_state.networking.outputs.vpc_id

  ingress {
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [data.terraform_remote_state.compute.outputs.alb_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
