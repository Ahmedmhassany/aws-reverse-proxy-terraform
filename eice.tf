resource "aws_ec2_instance_connect_endpoint" "main" {
  subnet_id          = "subnet-0a12dbb1af5a40706"
  security_group_ids = ["sg-09434442c445054a9"]
  preserve_client_ip = false

  tags = {
    Name = "reverse-proxy-eice"
  }
}
