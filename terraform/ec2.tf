# Bastion Host

resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.main["public_1"].id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  associate_public_ip_address = true

  key_name = "demo1-bastion-key"

  tags = {
    Name = "${var.project_name}-bastion"
  }
}