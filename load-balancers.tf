resource "aws_lb" "public" {
  name               = "public-app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.public_alb.id]

  subnets = [
    aws_subnet.public_1a.id,
    aws_subnet.public_1b.id
  ]
}

resource "aws_lb" "internal" {
  name               = "nternal-app-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.internal_alb.id]

  subnets = [
    aws_subnet.private_1a.id,
    aws_subnet.private_1b.id
  ]
}
