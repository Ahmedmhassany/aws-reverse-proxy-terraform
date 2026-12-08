import {
  to = aws_vpc.main
  id = "vpc-09cd22bb0b93cdc86"
}

import {
  to = aws_subnet.public_1a
  id = "subnet-03f193b62dbc58be3"
}

import {
  to = aws_subnet.public_1b
  id = "subnet-013fbde6207dc467f"
}

import {
  to = aws_subnet.private_1a
  id = "subnet-01e54c899d5c12153"
}

import {
  to = aws_subnet.private_1b
  id = "subnet-0a12dbb1af5a40706"
}

import {
  to = aws_internet_gateway.main
  id = "igw-0a78444a3c4ce0e65"
}

import {
  to = aws_route_table.public
  id = "rtb-098d190732b4b8acc"
}

import {
  to = aws_route_table.private_1a
  id = "rtb-002343fab92debbd3"
}

import {
  to = aws_route_table.private_1b
  id = "rtb-09aa1adddb337a743"
}

import {
  to = aws_route_table.main
  id = "rtb-07ae2ff65b0b6d8d5"
}

import {
  to = aws_route_table_association.private_1a
  id = "subnet-01e54c899d5c12153/rtb-002343fab92debbd3"
}

import {
  to = aws_route_table_association.public_1a
  id = "subnet-03f193b62dbc58be3/rtb-098d190732b4b8acc"
}

import {
  to = aws_route_table_association.public_1b
  id = "subnet-013fbde6207dc467f/rtb-098d190732b4b8acc"
}

import {
  to = aws_route_table_association.private_1b
  id = "subnet-0a12dbb1af5a40706/rtb-09aa1adddb337a743"
}



import {
  to = aws_vpc_endpoint.s3
  id = "vpce-03abbc6b30b45c5d3"
}

import {
  to = aws_security_group.public_alb
  id = "sg-0d1600f52088efd93"
}

import {
  to = aws_security_group.nginx_proxy
  id = "sg-0e2a398bf1dd24da2"
}

import {
  to = aws_security_group.internal_alb
  id = "sg-045f04438014cd16b"
}

import {
  to = aws_security_group.app_servers
  id = "sg-0aa87f14a8f0f2c29"
}

import {
  to = aws_security_group.eice_endpoint
  id = "sg-09434442c445054a9"
}
