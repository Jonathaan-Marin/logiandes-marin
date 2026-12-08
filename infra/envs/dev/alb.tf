resource "aws_lb" "main" {
  name               = "logiandes-dev-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [module.network.alb_sg_id]
  subnets         = module.network.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Project     = "LogiAndes"
    Environment = "dev"
    ManagedBy   = "OpenTofu"
  }
}

resource "aws_lb_target_group" "app" {
  name        = "logiandes-dev-app"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = module.network.vpc_id
  target_type = "instance"

  deregistration_delay = 10

  health_check {
    enabled             = true
    path                = "/healthz"
    protocol            = "HTTP"
    port                = "traffic-port"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_target_group_attachment" "app" {
  count = 2

  target_group_arn = aws_lb_target_group.app.arn
  target_id        = module.compute.app_instance_ids[count.index]
  port             = 8080
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
