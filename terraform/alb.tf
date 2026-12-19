# =================================
# Application Load Balancer
# =================================

resource "aws_lb" "app" {
  name               = "cloudops-lab-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.alb.id]

  subnets = [
    aws_subnet.main["public_1"].id,
    aws_subnet.main["public_2"].id
  ]

  tags = {
    Name = "${var.project_name}-alb"
  }
}


# =================================
# Target Group
# =================================

resource "aws_lb_target_group" "app" {
  name     = "cloudops-lab-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path = "/"
  }

  tags = {
    Name = "${var.project_name}-tg"
  }
}


# =================================
# HTTP Listener
# =================================

resource "aws_lb_listener" "app" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}