# AWS Two-AZ High-Availability Web Tier

Terraform infrastructure for a highly available NGINX web tier on AWS. The project provisions a custom VPC across two Availability Zones, keeps application instances in private subnets, and exposes them only through an internet-facing Application Load Balancer (ALB).

The environment was deployed and validated in **Asia Pacific (Mumbai) — `ap-south-1`**. Deployment evidence is retained locally in [`results_terraform/`](results_terraform/); review and redact those images before publishing them.

> **Lab project.** The configuration intentionally uses small instance sizes and HTTP to keep the exercise focused. Review the [production considerations](#production-considerations) before using it outside a learning environment.

## Highlights

- Multi-AZ VPC with two public and two private subnets
- Internet-facing ALB spanning both public subnets
- Auto Scaling Group across two private subnets (`min: 2`, `desired: 2`, `max: 4`)
- Amazon Linux 2023 application instances that install and start NGINX through launch-template user data
- Private instances reachable only from the ALB for web traffic
- Bastion host in a public subnet for SSH-based administration
- AWS Systems Manager Session Manager enabled through an EC2 instance profile
- NAT Gateway for private-subnet outbound connectivity

## Architecture

```mermaid
flowchart TB
    Internet((Internet)) -->|HTTP :80| ALB
    Admin[Administrator] -->|SSH :22| Bastion
    Admin -->|Session Manager| SSM[AWS Systems Manager]

    subgraph VPC[Custom VPC · 10.0.0.0/16]
        direction TB
        IGW[Internet Gateway]
        NAT[NAT Gateway\npublic subnet 1]

        subgraph Public[Public subnets · ap-south-1a / ap-south-1b]
            ALB[Application Load Balancer]
            Bastion[Bastion host]
        end

        subgraph Private[Private subnets · ap-south-1a / ap-south-1b]
            ASG[Auto Scaling Group\nNGINX on EC2]
        end

        TG[Target group · HTTP :80]
        IGW --> ALB
        IGW --> Bastion
        NAT --> IGW
        ASG --> NAT
        ALB --> TG --> ASG
        Bastion -->|SSH :22| ASG
        SSM --> ASG
    end
```

## Network design

| Layer | Availability Zone | CIDR | Purpose |
|---|---|---:|---|
| Public subnet 1 | `ap-south-1a` | `10.0.0.0/20` | ALB, bastion host, NAT Gateway |
| Public subnet 2 | `ap-south-1b` | `10.0.16.0/20` | ALB |
| Private subnet 1 | `ap-south-1a` | `10.0.128.0/20` | Auto Scaling Group capacity |
| Private subnet 2 | `ap-south-1b` | `10.0.144.0/20` | Auto Scaling Group capacity |

The public route table sends the default route through the Internet Gateway. Each private subnet has its own route table, with its default route through the NAT Gateway. This lets private instances retrieve packages and communicate with AWS services without public IP addresses.

## Request and administration paths

| Path | Port | Allowed by |
|---|---:|---|
| Internet → ALB | TCP 80 | ALB security group |
| ALB → application instances | TCP 80 | Application security group referencing the ALB security group |
| Administrator → bastion | TCP 22 | Bastion security group |
| Bastion → application instances | TCP 22 | Application security group referencing the bastion security group |
| Administrator → application instances | SSM | IAM instance profile with `AmazonSSMManagedInstanceCore` |

## Repository layout

```text
.
├── terraform/
│   ├── main.tf                 # VPC, subnets, gateways, routes
│   ├── alb.tf                  # ALB, target group, listener
│   ├── asg.tf                  # Auto Scaling Group
│   ├── launch_template.tf      # EC2 template and NGINX bootstrap
│   ├── security_groups.tf      # ALB, bastion, and application access
│   ├── iam.tf                  # SSM role and instance profile
│   ├── nat_gateway.tf          # Elastic IP and NAT Gateway
│   ├── variables.tf            # Inputs and defaults
│   └── outputs.tf              # VPC and ALB outputs
├── results_terraform/          # Deployment evidence — redact before publishing
└── README.md
```

## Prerequisites

- Terraform `~> 1.7`
- AWS CLI authenticated to an AWS account with permissions to create the listed networking, EC2, IAM, ELB, and Auto Scaling resources
- An existing EC2 key pair named `demo1-bastion-key` in `ap-south-1` (or update `key_name` in `ec2.tf` and `launch_template.tf`)
- An AWS budget or billing alert: NAT Gateways, ALBs, Elastic IPs, and EC2 instances can incur charges

## Deploy

1. Move into the Terraform directory and initialize providers:

   ```bash
   cd terraform
   terraform init
   ```

2. Format and review the execution plan:

   ```bash
   terraform fmt -recursive
   terraform validate
   terraform plan
   ```

3. Apply the configuration:

   ```bash
   terraform apply
   ```

4. Open the deployed application:

   ```bash
   terraform output -raw alb_dns_name
   ```

The NGINX page displays the serving instance ID and Availability Zone, making it easy to verify that traffic is reaching private instances behind the ALB.

## Validation completed

The included evidence records the following successful checks:

- ALB active and listening on HTTP port 80
- Two healthy registered targets, one in each Availability Zone
- NGINX page successfully served through the ALB
- EC2 instances running in private subnets
- SSM Agent online and Session Manager connectivity available
- VPC, subnets, route tables, NAT Gateway, security groups, IAM role, launch template, and Auto Scaling Group created

## Useful commands

```bash
# View the generated ALB endpoint
terraform output alb_dns_name

# Inspect planned changes after an edit
terraform plan

# Remove all lab infrastructure when finished
terraform destroy
```

## Security notes

- Application instances do not receive public IP addresses. Their web security group accepts traffic only from the ALB security group.
- The SSM instance profile attaches the AWS-managed `AmazonSSMManagedInstanceCore` policy, allowing Session Manager access without exposing SSH publicly on the application tier.
- Do not commit AWS credentials, private keys, state files containing sensitive values, or unredacted console screenshots.
- The current bastion rule permits SSH from `0.0.0.0/0`; the `admin_ip_cidr` variable is declared but is not yet applied to that rule. Restrict it to your trusted public IP/CIDR before deployment.

## Production considerations

This is a learning-focused foundation. For a production implementation, consider:

- Restrict bastion SSH access and prefer SSM-only administration where possible.
- Use HTTPS with ACM and redirect HTTP to HTTPS.
- Deploy one NAT Gateway per Availability Zone for stronger resilience and reduced cross-AZ traffic.
- Store Terraform state remotely with locking and encryption (for example, an S3 backend with DynamoDB locking where appropriate).
- Add ALB access logs, VPC Flow Logs, CloudWatch alarms, and AWS CloudTrail.
- Apply least-privilege IAM policies and use a dedicated deploy role.
- Pin or test AMI changes; the project intentionally selects the latest matching Amazon Linux 2023 AMI.

## Cost cleanup

Destroy the lab when you are finished to avoid charges:

```bash
cd terraform
terraform destroy
```

Confirm the plan carefully. In particular, ensure the NAT Gateway, ALB, EC2 capacity, and Elastic IP have been removed.

## Author

**Arshad Ahmed Akula**
