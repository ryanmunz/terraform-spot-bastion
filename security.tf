resource "aws_security_group" "spot_bastion_sg" {
  name        = "${var.env}-spot-bastion-sg"
  description = "Allow whitelisted SSH to ${var.env}-bastion-asg host"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH whitelist"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.whitelist
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.env}-spot-bastion-sg"
  }
}
