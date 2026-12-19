# Highly Available AWS VPC with ALB, Bastion Host, and SSM

This project documents a hands-on AWS network and application deployment built in the Mumbai Region (`ap-south-1`). It uses a two-Availability-Zone VPC, private application instances behind an Application Load Balancer (ALB), Auto Scaling, a bastion host for controlled SSH administration, and AWS Systems Manager (SSM) for agent-based access.

> This repository documents a completed lab environment. Resources were removed after validation to prevent ongoing AWS charges.

## What was implemented

- Custom VPC with CIDR block `10.0.0.0/16`
- Two public and two private subnets distributed across two Availability Zones
- Internet Gateway and a public NAT Gateway
- Internet-facing Application Load Balancer listening on HTTP port 80
- Auto Scaling Group spanning both private subnets (minimum 2, desired 2, maximum 4)
- NGINX application servers listening on port 8080
- Bastion host in a public subnet for SSH access to a private instance
- AWS Systems Manager Session Manager access to a private instance
- Security groups that restrict application traffic to the ALB and administration traffic to the bastion

## Architecture

```mermaid
flowchart TB
  User[Internet user] -->|HTTP :80| ALB
  Admin[Administrator] -->|SSH :22, trusted IP only| Bastion
  Admin -->|Session Manager| SSM[AWS Systems Manager]

  subgraph VPC[Custom VPC — 10.0.0.0/16]
    IGW[Internet Gateway]
    NAT[NAT Gateway\nPublic subnet 1A]

    subgraph Public[Public subnets]
      ALB[Application Load Balancer\nInternet-facing]
      Bastion[Bastion host\nPublic subnet 1A]
    end

    subgraph Private[Private application subnets]
      App1[EC2 application instance\nAZ 1A]
      App2[EC2 application instance\nAZ 1B + SSM]
    end

    ASG[Auto Scaling Group\nmin 2 · desired 2 · max 4]
    TG[Target group\nHTTP :8080]

    IGW --- ALB
    IGW --- Bastion
    NAT --> IGW
    App1 --> NAT
    App2 --> NAT
    ASG --> App1
    ASG --> App2
    ALB --> TG
    TG --> App1
    TG --> App2
    Bastion -->|SSH :22| App1
    SSM --> App2
  end
```

## Traffic and access paths

| Path | Protocol/port | Control |
|---|---:|---|
| Internet → ALB | HTTP / 80 | ALB security group allows public HTTP |
| ALB → application instances | HTTP / 8080 | Application security group allows only the ALB security group |
| Administrator → bastion | SSH / 22 | Bastion security group allows only a trusted `/32` public IP |
| Bastion → private application instance | SSH / 22 | Application security group allows only the bastion security group |
| Administrator → private application instance | SSM Session Manager | Instance profile with `AmazonSSMManagedInstanceCore` |

## Network layout

| Type | Availability Zone | CIDR |
|---|---|---|
| Public subnet 1 | `ap-south-1a` | `10.0.0.0/20` |
| Public subnet 2 | `ap-south-1b` | `10.0.16.0/20` |
| Private subnet 1 | `ap-south-1a` | `10.0.128.0/20` |
| Private subnet 2 | `ap-south-1b` | `10.0.144.0/20` |

The public route table sends `0.0.0.0/0` to the Internet Gateway. Both private route tables send their default route to the NAT Gateway, enabling outbound package installation and SSM connectivity without directly exposing private instances to the internet.

## Validation results

- Two target instances registered as healthy in the ALB target group.
- The ALB successfully served an NGINX response from each Availability Zone.
- SSH access to a private server succeeded through the bastion host.
- SSM Session Manager access succeeded for the SSM-managed private server.
- NGINX was enabled and tested locally on port 8080.

See [deployment and validation notes](docs/deployment-and-validation.md) and [security design](docs/security.md) for the implementation details.

## Important lab note

NGINX was configured manually during validation. Since application instances belong to an Auto Scaling Group, a replacement instance would not retain manual configuration. A production-ready next step is to add the NGINX setup to launch-template User Data, an AMI pipeline, or configuration management.

## Repository structure

```text
.
├── README.md
├── docs/
│   ├── deployment-and-validation.md
│   ├── security.md
│   └── screenshots.md
└── assets/
    └── screenshots/       # Redacted evidence images only
```

## Improvements for production

- Use one NAT Gateway per Availability Zone for resilience and to avoid cross-AZ NAT traffic.
- Automate server configuration through launch-template User Data or an image pipeline.
- Use HTTPS with ACM and redirect HTTP to HTTPS.
- Prefer SSM-only administration where practical, reducing reliance on SSH/bastion access.
- Add CloudWatch alarms, access logging, and VPC Flow Logs.

## Cleanup

The lab resources were deleted after testing. When reproducing this environment, delete the NAT Gateway, load balancer, Auto Scaling Group, EC2 instances, Elastic IP allocations, and other billable resources when finished.

## Author

**Arshad Ahmed Akula**  

Cloud / DevOps Engineer  
[GitHub: @arshadahmedakula](https://github.com/arshadahmedakula) | [Email: arshadknl2002@gmail.com](mailto:arshadknl2002@gmail.com)
