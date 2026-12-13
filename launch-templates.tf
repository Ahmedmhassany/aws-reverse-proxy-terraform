resource "aws_launch_template" "nginx_proxy" {
  name          = "nginx-proxy-template"
  description   = "Fix User Data shebang"
  image_id      = "ami-05b026c6eac63e77b"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.nginx_proxy.id
  ]

  user_data = base64encode(templatefile("${path.module}/nginx-user-data.sh.tftpl", {
    internal_alb_dns = aws_lb.internal.dns_name
  }))

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "nginx-proxy"
    }
  }
}

resource "aws_launch_template" "app_server" {
  name          = "app-server-template"
  description   = "Launch template for private application servers"
  image_id      = "ami-07fc49651f62c2488"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.app_servers.id
  ]

  user_data = filebase64("${path.module}/app-server-user-data.sh")

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }
}
