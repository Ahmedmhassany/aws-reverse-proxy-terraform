# Ingress rules

resource "aws_vpc_security_group_ingress_rule" "internal_alb_from_nginx" {
  security_group_id            = aws_security_group.internal_alb.id
  referenced_security_group_id = aws_security_group.nginx_proxy.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_vpc_security_group_ingress_rule" "public_alb_http" {
  security_group_id = aws_security_group.public_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "nginx_from_public_alb" {
  security_group_id            = aws_security_group.nginx_proxy.id
  referenced_security_group_id = aws_security_group.public_alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_vpc_security_group_ingress_rule" "nginx_ssh_from_eice" {
  security_group_id            = aws_security_group.nginx_proxy.id
  referenced_security_group_id = aws_security_group.eice_endpoint.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "nginx_ssh_from_ip" {
  security_group_id = aws_security_group.nginx_proxy.id
  cidr_ipv4         = "105.181.12.17/32"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "app_ssh_from_eice" {
  security_group_id            = aws_security_group.app_servers.id
  referenced_security_group_id = aws_security_group.eice_endpoint.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "app_http_from_internal_alb" {
  security_group_id            = aws_security_group.app_servers.id
  referenced_security_group_id = aws_security_group.internal_alb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_vpc_security_group_ingress_rule" "eice_ssh_from_ip" {
  security_group_id = aws_security_group.eice_endpoint.id
  cidr_ipv4         = "105.181.12.17/32"
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# Egress rules

resource "aws_vpc_security_group_egress_rule" "app_https_to_s3" {
  security_group_id = aws_security_group.app_servers.id
  prefix_list_id    = "pl-c3aa4faa"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "app_all_to_internal_alb" {
  security_group_id            = aws_security_group.app_servers.id
  referenced_security_group_id = aws_security_group.internal_alb.id
  ip_protocol                  = "-1"
}

resource "aws_vpc_security_group_egress_rule" "internal_alb_all" {
  security_group_id = aws_security_group.internal_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "eice_ssh_to_app" {
  security_group_id            = aws_security_group.eice_endpoint.id
  referenced_security_group_id = aws_security_group.app_servers.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_vpc_security_group_egress_rule" "public_alb_all" {
  security_group_id = aws_security_group.public_alb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "nginx_all" {
  security_group_id = aws_security_group.nginx_proxy.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "eice_ssh_to_nginx" {
  security_group_id            = aws_security_group.eice_endpoint.id
  referenced_security_group_id = aws_security_group.nginx_proxy.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}
