locals {
  name_prefix = "${var.prefix}-${var.environment}"
  vpc_id      = data.terraform_remote_state.networking.outputs.vpc_id
  public_subs = data.terraform_remote_state.networking.outputs.public_subnet_ids
}

# 1. The ECS Cluster (The Logical Grouping)
resource "aws_ecs_cluster" "this" {
  name = "${local.name_prefix}-cluster"
}

# 2. Security Group for the Load Balancer (Public access)
resource "aws_security_group" "alb_sg" {
  name   = "${local.name_prefix}-alb-sg"
  vpc_id = local.vpc_id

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

# 3. The Load Balancer
resource "aws_lb" "this" {
  name               = "${local.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = local.public_subs
}

# 4. Default Target Group (Where traffic goes)
resource "aws_lb_target_group" "fb" {
  name        = "${local.name_prefix}-tg"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  target_type = "ip" # Required for Fargate

  health_check {
    path = "/api/health" # Formbricks health endpoint
  }
}

# 5. Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.fb.arn
  }
}
