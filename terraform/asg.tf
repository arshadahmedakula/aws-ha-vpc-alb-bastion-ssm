# Auto Scaling Group

resource "aws_autoscaling_group" "app" {
  name = "${var.project_name}-asg"

  min_size         = 2
  desired_capacity = 2
  max_size         = 4
  target_group_arns = [aws_lb_target_group.app.arn]

  vpc_zone_identifier = [
    aws_subnet.main["private_1"].id,
    aws_subnet.main["private_2"].id
  ]

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-asg-instance"
    propagate_at_launch = true
  }
  
}