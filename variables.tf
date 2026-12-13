variable "admin_ssh_cidr" {
  description = "IP range (CIDR) allowed to SSH to the Nginx proxies and the EC2 Instance Connect Endpoint, for example 203.0.113.10/32. Set it in terraform.tfvars (not committed) or as TF_VAR_admin_ssh_cidr."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_ssh_cidr))
    error_message = "admin_ssh_cidr must be an IPv4 CIDR block, for example 203.0.113.10/32."
  }
}
