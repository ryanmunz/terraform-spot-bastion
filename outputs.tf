output "spot_bastion_record_name" {
  description = "FQDN of the spot bastion A record"
  value       = "spot-bastion.${aws_route53_zone.spot_bastion_zone.name}"
}

output "spot_bastion_zone_name_servers" {
  description = "Name servers for the Route53 hosted zone"
  value       = aws_route53_zone.spot_bastion_zone.name_servers
}
