output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets, one per AZ."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, one per AZ."
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "IDs of the database subnets, one per AZ."
  value       = aws_subnet.database[*].id
}

output "nat_gateway_ids" {
  description = "IDs of the NAT gateways. Length is 1 if single_nat_gateway is true, otherwise one per AZ."
  value       = aws_nat_gateway.this[*].id
}

output "internet_gateway_id" {
  description = "ID of the internet gateway."
  value       = aws_internet_gateway.this.id
}

output "public_route_table_id" {
  description = "ID of the shared public route table."
  value       = aws_route_table.public.id
}

output "private_route_table_ids" {
  description = "IDs of the private route tables. Length is 1 if single_nat_gateway is true, otherwise one per AZ."
  value       = aws_route_table.private[*].id
}

output "database_route_table_ids" {
  description = "ID of the database route table, wrapped in a list for interface consistency with the other tiers."
  value       = [aws_route_table.database.id]
}

output "flow_log_id" {
  description = "ID of the VPC flow log, if enable_flow_logs is true."
  value       = var.enable_flow_logs ? aws_flow_log.this[0].id : null
}

output "s3_vpc_endpoint_id" {
  description = "ID of the S3 gateway VPC endpoint, if enable_s3_endpoint is true."
  value       = var.enable_s3_endpoint ? aws_vpc_endpoint.s3[0].id : null
}
