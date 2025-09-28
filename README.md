# Terraform Spot Bastion

This project uses Terraform to deploy a bastion host using AWS Spot pricing discoverable via DNS.

---

## Overview

This stands up a single AWS spot instance using ASGs whenever the price is below a chosen value. The instance automatically updates the spot-bastion.${var.env}.local CNAME using user_data scripting.
The terraform exports variables suitable for another module to point your DNS infrastructure at the local domain, or for you to update your infrastructure manually (ex: with a pfSense domain override)

AWS can give you a score as to how likely your spot capacity request is likely to succeed. Note, this functionality is unavailable in some regions.
```bash
#!/bin/bash -xe
aws ec2 get-spot-placement-scores \
  --target-capacity 1 \
  --instance-types t4g.nano t3.nano t3a.nano
```

### Components:

- AWS Launch Template: Configures the spot instance with appropriate security settings and user data
- Auto Scaling Group: Maintains a single instance capacity for the bastion host
- Route53 Hosted Zone: Manages DNS records for bastion accessibility
- IAM Role & Permissions: Grants the instance permissions to update Route53 records
- Security Group: Restricts SSH access to whitelisted CIDR blocks
- User Data script template: Fires on instance start to update DNS

### Variables

- env           = "european-bounce"        # Environment identifier
- key_pair_name = "my-key-pair"            # Pre-existing SSH key pair name
- vpc_id        = "vpc-123456"             # VPC ID where bastion will run, required to setup the security group
- subnet_ids    = ["subnet-1", "subnet-2"] # Subnet IDs for instance placement
- whitelist     = ["1.2.3.4/32"]           # CIDR blocks allowed SSH access
- image_id      = "ami-123456"             # AMI ID (Tested with Amazon Linux 2023)
- instance_type = "t4g.nano"               # Instance type (defaults to t4g.nano)
- spot_bid      = "0.0039"                 # Spot instance bid price

---

## Known Limitations

The auto scaling group maintains exactly one instance, which can become unavailable if spot prices exceed your spot_bid in every az you have a subnet in. More azs or a higher spot_bid means more availability. You can review historical spot prices under EC2 -> Spot Requests -> Pricing History

The DNS record update occurs through the instance's user data script during initial boot. It will wipe out any existing cname records to point back to the instance's DNS entry.
