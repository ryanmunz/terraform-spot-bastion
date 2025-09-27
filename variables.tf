# You will need to set these variables on the cli or in tfvars
variable "env" {
  description = "Environment id to inject into tag names"
  type        = string
}
variable "key_pair_name" {
  description = "Name of your pre-staged ssh key pair"
  type        = string
}
variable "vpc_id" {
  description = "VPC id that your bastion will run in"
  type        = string
}
variable "subnet_ids" {
  description = "Subnet ids you'll bid in. This determines AZs"
  type        = list(string)
}
variable "whitelist" {
  description = "List of cidrs whitelisted for ssh access"
  type        = list(string)
}
variable "image_id" {
  description = "AMI ID for your host, tested with Amazon Linux 2023"
  type        = string
}
# Below is set assuming a t4g.nano in eu-central-2 (Spain)
# This AMI must have the aws cli command. Amazon Linux 2023 is prefered
variable "instance_type" {
  description = "Instance type to use, must be compatible with AMI ID. Defaults to t4g.nano"
  type        = string
  default     = "t4g.nano"
}
# History example: https://eu-south-2.console.aws.amazon.com/ec2/home?region=eu-south-2#SpotInstances:
variable "spot_bid" {
  description = "Your spot price bid. You'll need to figure this out based on your instance type"
  type        = string
  default     = "0.0039"
}
