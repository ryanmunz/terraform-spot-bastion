# To find the instance, replace with the appropriate values from the data outputs after apply
# nslookup -type=CNAME spot-bastion.env.discover ns-1234.awsdns-01.org
resource "aws_route53_zone" "spot_bastion_zone" {
  name = "${var.env}.discover"

  tags = {
    Name = "${var.env}-spot-bastion-zone"
  }
}
