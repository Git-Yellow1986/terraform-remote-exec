
resource "aws_instance" "remote-server" {

  ami                    = "ami-09c813fb71547fc4f"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.sg_group.id]

  provisioner "local-exec" {
    command = "echo ${self.private_ip} > private_ip.txt"
  }

  connection {
    type     = "ssh"
    user     = "ec2-user"
    password = "DevOps321"
    host     = self.public_ip
  }

  provisioner "remote-exec" {
    inline = [ # we can run no. of commands in inline i.e. inside of the server
      "sudo dnf install ansible -y",
      "sudo dnf install nginx -y",
      "sudo systemctl start nginx",
      "sudo systemctl enable nginx",

    ]
  }

  tags = {
    Name = "Server-remote"
  }
}


resource "aws_security_group" "sg_group" {
  name        = "Allow all SSH to Everybody "
  description = "Allow inbound trafic and all outbound traffic"

  # egress {} , called block

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1" # Everything
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  ingress {
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks      = ["0.0.0.0/0"] # Allow from everyone
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name = "Allow All"
  }
}
