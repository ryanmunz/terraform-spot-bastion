resource "aws_launch_template" "spot_bastion_template" {
  name          = "${var.env}-spot-bastion-template"
  image_id      = var.image_id
  instance_type = var.instance_type
  key_name      = var.key_pair_name

  # Security options
  vpc_security_group_ids = [aws_security_group.spot_bastion_sg.id]
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  iam_instance_profile {
    arn = aws_iam_instance_profile.spot_bastion_profile.arn
  }

  instance_market_options {
    market_type = "spot"
    spot_options {
      max_price = var.spot_bid
    }
  }

  # We're automatically updating a DNS record
  user_data = base64encode(templatefile("${path.module}/templates/spot-bastion-setup.tpl", {
    route53_zone_id   = aws_route53_zone.spot_bastion_zone.zone_id
    route53_zone_name = aws_route53_zone.spot_bastion_zone.name
  }))

  tags = {
    Name = "${var.env}-spot-bastion-template"
  }
}

resource "aws_autoscaling_group" "spot_bastion_asg" {
  name               = "${var.env}-spot-bastion-asg"
  desired_capacity   = 1
  max_size           = 1
  min_size           = 1
  vpc_zone_identifier = var.subnet_ids

  launch_template {
    id      = aws_launch_template.spot_bastion_template.id
    version = "$Latest"
  }

  ignore_failed_scaling_activities = true

  wait_for_capacity_timeout = "0"

  tag {
    key                 = "Name"
    value               = "${var.env}-spot-bastion-asg"
    propagate_at_launch = true
  }
}
