resource "aws_autoscaling_group" "app_server" {
  name                      = "app-server-asg"
  min_size                  = 1
  desired_capacity          = 1
  max_size                  = 1
  health_check_type         = "EC2"
  health_check_grace_period = 300
  default_cooldown          = 300

  vpc_zone_identifier = [
    aws_subnet.private_1a.id,
    aws_subnet.private_1b.id
  ]

  target_group_arns = [
    aws_lb_target_group.app_server.arn
  ]

  launch_template {
    id      = aws_launch_template.app_server.id
    version = "$Default"
  }

  tag {
    key                 = "Name"
    value               = "app-server"
    propagate_at_launch = true
  }
  lifecycle {
    ignore_changes = [
      force_delete,
      force_delete_warm_pool,
      ignore_failed_scaling_activities,
      wait_for_capacity_timeout
    ]
  }
}

resource "aws_autoscaling_group" "nginx_proxy" {
  name                      = "nginx-proxy-asg"
  min_size                  = 1
  desired_capacity          = 1
  max_size                  = 1
  health_check_type         = "ELB"
  health_check_grace_period = 300
  default_cooldown          = 300

  vpc_zone_identifier = [
    aws_subnet.public_1a.id,
    aws_subnet.public_1b.id
  ]

  target_group_arns = [
    aws_lb_target_group.nginx_proxy.arn
  ]

  launch_template {
    id      = aws_launch_template.nginx_proxy.id
    version = "2"
  }

  tag {
    key                 = "Name"
    value               = "nginx-proxy"
    propagate_at_launch = true
  }
  lifecycle {
    ignore_changes = [
      force_delete,
      force_delete_warm_pool,
      ignore_failed_scaling_activities,
      wait_for_capacity_timeout
    ]
  }
}
