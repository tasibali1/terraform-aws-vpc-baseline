variable "name" {
  description = "Base name applied to the VPC and all child resources, e.g. \"payments-prod\"."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC. Subnets are carved out of this via cidrsubnet()."
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones to spread subnets and NAT gateways across. One public/private/database subnet is created per AZ."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all private subnets instead of one per AZ. Cuts NAT cost roughly 3x but removes AZ-level fault isolation for outbound traffic."
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Enable VPC flow logs to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "CloudWatch Logs retention for VPC flow logs. Kept as a variable since retention requirements differ a lot between dev and regulated prod accounts."
  type        = number
  default     = 30
}

variable "enable_s3_endpoint" {
  description = "Create an S3 gateway VPC endpoint and associate it with the private and database route tables."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource in the module, merged with a resource-specific Name tag."
  type        = map(string)
  default     = {}
}
