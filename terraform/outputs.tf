output "vpc_id" {
  value = module.vpc.vpc_id
}

output "ec2_public_ip" {
  value = module.ec2.public_ip
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/${var.key_name} ubuntu@${module.ec2.public_ip}"
}

