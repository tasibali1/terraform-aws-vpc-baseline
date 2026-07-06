# terraform-aws-vpc-baseline

Opinionated three-tier VPC (public/private/database) with NAT, flow logs, and an S3 gateway endpoint wired up by default. Built for teams that want a sane starting point without pulling in a giant multi-purpose module.

## Usage

```hcl
module "vpc" {
  source = "github.com/tasib-ali/terraform-aws-vpc-baseline"

  name     = "payments-prod"
  vpc_cidr = "10.30.0.0/16"
  azs      = ["us-east-1a", "us-east-1b", "us-east-1c"]

  single_nat_gateway = false # HA NAT for prod

  tags = {
    Environment = "prod"
    Team        = "platform"
  }
}
```

See `examples/complete` for a full working example including provider setup.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | Base name applied to the VPC and all child resources, e.g. "payments-prod". | `string` | n/a | yes |
| vpc\_cidr | CIDR block for the VPC. Subnets are carved out of this via cidrsubnet(). | `string` | `"10.0.0.0/16"` | no |
| azs | Availability zones to spread subnets and NAT gateways across. One public/private/database subnet is created per AZ. | `list(string)` | `["us-east-1a", "us-east-1b", "us-east-1c"]` | no |
| single\_nat\_gateway | Use one NAT gateway for all private subnets instead of one per AZ. Cuts NAT cost roughly 3x but removes AZ-level fault isolation for outbound traffic. | `bool` | `true` | no |
| enable\_flow\_logs | Enable VPC flow logs to CloudWatch Logs. | `bool` | `true` | no |
| flow\_logs\_retention\_days | CloudWatch Logs retention for VPC flow logs. Kept as a variable since retention requirements differ a lot between dev and regulated prod accounts. | `number` | `30` | no |
| enable\_s3\_endpoint | Create an S3 gateway VPC endpoint and associate it with the private and database route tables. | `bool` | `true` | no |
| tags | Tags applied to every resource in the module, merged with a resource-specific Name tag. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc\_id | ID of the VPC. |
| vpc\_cidr\_block | CIDR block of the VPC. |
| public\_subnet\_ids | IDs of the public subnets, one per AZ. |
| private\_subnet\_ids | IDs of the private subnets, one per AZ. |
| database\_subnet\_ids | IDs of the database subnets, one per AZ. |
| nat\_gateway\_ids | IDs of the NAT gateways. Length is 1 if single\_nat\_gateway is true, otherwise one per AZ. |
| internet\_gateway\_id | ID of the internet gateway. |
| public\_route\_table\_id | ID of the shared public route table. |
| private\_route\_table\_ids | IDs of the private route tables. Length is 1 if single\_nat\_gateway is true, otherwise one per AZ. |
| database\_route\_table\_ids | ID of the database route table, wrapped in a list for interface consistency with the other tiers. |
| flow\_log\_id | ID of the VPC flow log, if enable\_flow\_logs is true. |
| s3\_vpc\_endpoint\_id | ID of the S3 gateway VPC endpoint, if enable\_s3\_endpoint is true. |

## Notes / Caveats

- `single_nat_gateway = true` (the default) is a dev/staging cost optimization. It routes every private subnet's egress through one NAT gateway in one AZ, which means a single point of failure for outbound internet access from private subnets. Set it to `false` for anything that needs real HA — the cost is roughly one NAT gateway per AZ instead of one total.
- Database subnets get their own route table with no `0.0.0.0/0` route. That's intentional isolation, not a missing feature — if a workload in the database tier genuinely needs outbound internet access, add the route explicitly rather than pointing it at the private route table.
- Flow logs default to on and write to CloudWatch Logs, which has its own cost (ingestion + storage) on top of the log group's retention setting. If you're running many VPCs in an account and don't need per-VPC logs, consider `enable_flow_logs = false` and centralizing at the org level instead.
- The S3 gateway endpoint is free and has no throughput limits, so there's little reason to disable it, but `enable_s3_endpoint = false` is there for accounts with existing endpoint management (e.g. Resource Access Manager shared endpoints) that would conflict with a per-VPC one.
- CIDR allocation leaves gaps between tiers (see `cidrsubnet` calls in `main.tf`) so subnets can be resized later without renumbering the whole VPC. This assumes a `/16` or similarly sized VPC CIDR; a `/24` VPC will run out of room for three `/20`-per-tier subnet blocks — size `vpc_cidr` accordingly for smaller footprints.
- No IPv6 support yet. Wasn't needed for the workloads this module was built for.
