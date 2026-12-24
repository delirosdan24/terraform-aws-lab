resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "web" {
  name   = "tf-lab-web"
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "web" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  user_data = join("\n", [
    "#!/bin/bash",
    "dnf install -y httpd",
    "echo '<!DOCTYPE html><title>Terraform AWS Lab</title><style>body{margin:0;min-height:100vh;display:grid;place-content:center;text-align:center;background:#0f172a;color:#fff;font-family:sans-serif}h1{font-size:48px;margin:0}p{color:#94a3b8;font-size:22px}</style><h1>Deployed by Deli with Terraform</h1><p>VPC + EC2 + Apache on AWS Singapore</p>' > /var/www/html/index.html",
    "systemctl enable --now httpd"
  ])

  depends_on = [aws_route_table_association.public]

  tags = {
    Name = "tf-lab-web"
  }
}

output "website" {
  value = "http://${aws_instance.web.public_ip}"
}