# Autoscaling groups do not support attaching EIPs automatically
# This role configuration allows a userData script to do this automatically
resource "aws_iam_role" "spot_bastion_role" {
  name = "${var.env}-spot-bastion-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.env}-spot-bastion-role"
  }
}

resource "aws_iam_policy" "spot_bastion_policy" {
  name        = "${var.env}-spot-bastion-policy"
  description = "Allows EC2 instance to update Route53 record"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets"
        ]
        Resource = "arn:aws:route53:::hostedzone/${aws_route53_zone.spot_bastion_zone.zone_id}"
      },
      {
        Effect = "Allow"
        Action = [
          "route53:GetChange"
        ]
        Resource = "arn:aws:route53:::change/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "spot_bastion_role_attachment" {
  role       = aws_iam_role.spot_bastion_role.name
  policy_arn = aws_iam_policy.spot_bastion_policy.arn
}

resource "aws_iam_instance_profile" "spot_bastion_profile" {
  name = "${var.env}-spot-bastion-profile"
  role = aws_iam_role.spot_bastion_role.name
}
