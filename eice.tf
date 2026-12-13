resource "aws_ec2_instance_connect_endpoint" "main" {
  subnet_id          = aws_subnet.private_1b.id
  security_group_ids = [aws_security_group.eice_endpoint.id]
  preserve_client_ip = false

  tags = {
    Name = "reverse-proxy-eice"
  }
}
