# AWS Two-AZ High-Availability CloudOps Infrastructure (Terraform)

A production-inspired, fault-tolerant **Two-Availability-Zone (Two-AZ) web infrastructure on AWS**, provisioned declaratively with **Terraform** and validated end-to-end in `ap-south-1` (Mumbai). This project demonstrates core CloudOps and DevOps engineering patterns: custom multi-tier VPC design, security-group chaining, auto-scaling private compute, zero-downtime ASG Instance Refreshes, IMDSv2-enforced instance bootstrapping, and keyless operations via AWS Systems Manager (SSM).

**Quick Repository Navigation:** [Terraform Source (terraform/)](https://www.google.com/search?q=terraform%2F) · [Verification Screenshots (results\_terraform/)](https://www.google.com/search?q=results_terraform%2F) · [Security Guide (security.md)](https://www.google.com/search?q=security.md) · [Deployment \& Validation (deployment-and-validation.md)](https://www.google.com/search?q=deployment-and-validation.md) · [Screenshots Index (screenshots.md)](https://www.google.com/search?q=screenshots.md)

## Architecture Overview

Inbound HTTP traffic enters through an internet-facing **Application Load Balancer (ALB)** deployed across two public subnets (`ap-south-1a` and `ap-south-1b`) and is distributed to an **Auto Scaling Group (ASG)** of Nginx web servers running strictly inside isolated private subnets. Private instances have no public IPv4 addresses; outbound internet access for `dnf` package installation and SSM agent connectivity is routed through a **NAT Gateway**. Each instance enforces **IMDSv2** and serves a live status dashboard displaying its own **Availability Zone** and **Instance ID**, making multi-AZ traffic distribution and self-healing immediately verifiable.

```mermaid
flowchart TB
    Internet(["Internet Users & Admin"]) --> IGW["Internet Gateway"]

    subgraph VPC["Custom VPC (10.0.0.0/16) — ap-south-1"]
        IGW --> ALB["Application Load Balancer<br/>(HTTP :80 | alb-sg)"]

        subgraph AZ1["Availability Zone: ap-south-1a"]
            subgraph PUB1["Public Subnet 1 (10.0.0.0/20)"]
                NAT["NAT Gateway + EIP"]
                Bastion["Bastion Host<br/>(t3.micro | bastion-sg)"]
            end
            subgraph PRIV1["Private Subnet 1 (10.0.128.0/20)"]
                EC2_1["EC2 App Server (Nginx + IMDSv2)<br/>(t3.micro | private-ec2-sg | SSM Role)"]
            end
        end

        subgraph AZ2["Availability Zone: ap-south-1b"]
            subgraph PUB2["Public Subnet 2 (10.0.16.0/20)"]
                ALB_EN2["ALB Endpoint (ap-south-1b)"]
            end
            subgraph PRIV2["Private Subnet 2 (10.0.144.0/20)"]
                EC2_2["EC2 App Server (Nginx + IMDSv2)<br/>(t3.micro | private-ec2-sg | SSM Role)"]
            end
        end

        ALB -->|"HTTP :80 (Target Group)"| EC2_1
        ALB -->|"HTTP :80 (Target Group)"| EC2_2
        Bastion -.->|"SSH :22"| EC2_1
        Bastion -.->|"SSH :22"| EC2_2
        EC2_1 -.->|"Outbound 0.0.0.0/0"| NAT
        EC2_2 -.->|"Outbound 0.0.0.0/0"| NAT
        NAT --> IGW
    end
```

## Key Engineering Highlights

- **Multi-AZ High Availability & Self-Healing**: An Auto Scaling Group (`min: 2`, `desired: 2`, `max: 4`) spans `ap-south-1a` and `ap-south-1b` behind an Application Load Balancer with active `/` HTTP health checks (`2/2` targets Healthy), automatically replacing unhealthy or terminated instances. ([ASG Code](https://www.google.com/search?q=terraform%2Fasg.tf) · [ALB Code](https://www.google.com/search?q=terraform%2Falb.tf) · [Target Group Proof](https://www.google.com/search?q=results_terraform%2FTG.png))
- **Zero-Downtime Rolling Updates (ASG Instance Refresh)**: Validated with two **100% Successful** Auto Scaling Group Instance Refreshes using Launch Template `$Latest`, enabling safe rolling rollouts of configuration and `user_data` updates without service interruption. ([Instance Refresh Proof](https://www.google.com/search?q=results_terraform%2FASG_instance_refresh.png))
- **Defense-in-Depth Network Isolation**: Application servers reside exclusively in private subnets with zero public IPv4 addresses. Security group chaining restricts private EC2 ingress to HTTP (`80`) strictly from `alb-sg` and SSH (`22`) strictly from `bastion-sg`. ([Security Groups Code](https://www.google.com/search?q=terraform%2Fsecurity_groups.tf) · [Private SG Proof](https://www.google.com/search?q=results_terraform%2FSG_EC2.png))
- **Keyless Operations with AWS SSM**: An IAM Role (`AmazonSSMManagedInstanceCore`) and Instance Profile (`aws-two-az-cloudops-lab-ec2-ssm-profile`) are attached to every ASG instance via the Launch Template, verified **Online & Connected** in SSM Session Manager across both Availability Zones. ([IAM Code](https://www.google.com/search?q=terraform%2Fiam.tf) · [SSM Proof 1a](https://www.google.com/search?q=results_terraform%2FEC2_1a_connected_SSM.png) · [SSM Proof 1b](https://www.google.com/search?q=results_terraform%2FEC2_1b_connected_SSM.png))
- **IMDSv2-Enforced Dynamic Bootstrapping**: All EC2 instances run with `IMDSv2: Required`. Launch Template `user_data` installs and starts Nginx on Amazon Linux 2023 and fetches `availability-zone` and `instance-id` via IMDSv2 session tokens (`X-aws-ec2-metadata-token-ttl-seconds: 21600`) to render a live health dashboard. ([Launch Template Code](https://www.google.com/search?q=terraform%2Flaunch_template.tf) · [Live App Proof](https://www.google.com/search?q=results_terraform%2FResult_1a.png))
- **DRY, Maintainable Infrastructure as Code**: Uses `locals` and `for_each` maps to provision subnets, per-subnet private route tables, and route-table associations without code duplication, paired with a dynamic `data "aws_ami"` lookup for the latest official Amazon Linux 2023 image (`al2023-ami-2023.*-x86_64`). ([VPC Code](https://www.google.com/search?q=terraform%2Fmain.tf) · [AMI Lookup](https://www.google.com/search?q=terraform%2Fami.tf))

## Live Deployment Evidence & Interactive Verification

All resources were provisioned via Terraform and verified end-to-end in `ap-south-1`. Click any preview image below to view it in full resolution, or [browse the complete results\_terraform/ evidence directory](https://www.google.com/search?q=results_terraform%2F).

### 1. Multi-AZ Load Balancing (Live Application Traffic)

Refreshing the Application Load Balancer DNS endpoint confirms active round-robin traffic distribution between isolated private EC2 instances in **`ap-south-1a`** and **`ap-south-1b`**:

| Availability Zone `ap-south-1a` | Availability Zone `ap-south-1b` |
| :---: | :---: |
| [Live Traffic from ap-south-1a](https://www.google.com/search?q=results_terraform%2FResult_1a.png) | [Live Traffic from ap-south-1b](https://www.google.com/search?q=results_terraform%2FResult_1b.png) |
| [View Full Image (Result\_1a.png)](https://www.google.com/search?q=results_terraform%2FResult_1a.png) | [View Full Image (Result\_1b.png)](https://www.google.com/search?q=results_terraform%2FResult_1b.png) |

### 2. End-to-End Architecture Resource Maps

| AWS VPC Resource Map | ALB Resource Map (`2/2` Healthy Targets) |
| :---: | :---: |
| [VPC Resource Map](https://www.google.com/search?q=results_terraform%2FVPC.png) | [ALB Resource Map](https://www.google.com/search?q=results_terraform%2FLB_map.png) |
| [View Full Image (VPC.png)](https://www.google.com/search?q=results_terraform%2FVPC.png) | [View Full Image (LB\_map.png)](https://www.google.com/search?q=results_terraform%2FLB_map.png) |

### 3. Rolling Updates & Keyless Private Access (SSM)

| ASG Rolling Instance Refresh (`100%` Successful) | Keyless SSM Session Manager (`Online / Connected`) |
| :---: | :---: |
| [ASG Instance Refresh](https://www.google.com/search?q=results_terraform%2FASG_instance_refresh.png) | [Private EC2 SSM Connected](https://www.google.com/search?q=results_terraform%2FEC2_1a_connected_SSM.png) |
| [View Full Image (ASG\_instance\_refresh.png)](https://www.google.com/search?q=results_terraform%2FASG_instance_refresh.png) | [View Full Image (EC2\_1a\_connected\_SSM.png)](https://www.google.com/search?q=results_terraform%2FEC2_1a_connected_SSM.png) |

### 4. Interactive IaC-to-Console Verification Matrix

Jump directly from each provisioned AWS layer to its Terraform source file and corresponding AWS Console verification screenshot:

| Infrastructure Layer | Verified State | Terraform Source | Console Evidence |
| :--- | :--- | :--- | :--- |
| **VPC & 4 Subnets (2 AZs)** | `10.0.0.0/16` across `ap-south-1a` & `1b` | [terraform/main.tf](https://www.google.com/search?q=terraform%2Fmain.tf) | [VPC.png](https://www.google.com/search?q=results_terraform%2FVPC.png) · [Subnets.png](https://www.google.com/search?q=results_terraform%2FSubnets.png) |
| **Internet & NAT Gateways** | IGW Attached, NAT Available with EIP | [terraform/nat\_gateway.tf](https://www.google.com/search?q=terraform%2Fnat_gateway.tf) | [IGW.png](https://www.google.com/search?q=results_terraform%2FIGW.png) · [NAT.png](https://www.google.com/search?q=results_terraform%2FNAT.png) · [Elastic\_ip2.png](https://www.google.com/search?q=results_terraform%2FElastic_ip2.png) |
| **Public & Private Route Tables** | Explicit subnet associations (`0.0.0.0/0` Active) | [terraform/main.tf](https://www.google.com/search?q=terraform%2Fmain.tf) | [RT\_public.png](https://www.google.com/search?q=results_terraform%2FRT_public.png) · [RT\_private1.png](https://www.google.com/search?q=results_terraform%2FRT_private1.png) · [RT\_private2.png](https://www.google.com/search?q=results_terraform%2FRT_private2.png) |
| **Application Load Balancer & TG** | Active HTTP `:80`, `2/2` Healthy Targets | [terraform/alb.tf](https://www.google.com/search?q=terraform%2Falb.tf) | [LB.png](https://www.google.com/search?q=results_terraform%2FLB.png) · [LB\_map.png](https://www.google.com/search?q=results_terraform%2FLB_map.png) · [TG.png](https://www.google.com/search?q=results_terraform%2FTG.png) |
| **Launch Template & ASG** | `2–4` capacity, 2× `100%` Instance Refreshes | [terraform/launch\_template.tf](https://www.google.com/search?q=terraform%2Flaunch_template.tf) · [terraform/asg.tf](https://www.google.com/search?q=terraform%2Fasg.tf) | [Launch\_template.png](https://www.google.com/search?q=results_terraform%2FLaunch_template.png) · [ASG.png](https://www.google.com/search?q=results_terraform%2FASG.png) · [ASG\_instance\_refresh.png](https://www.google.com/search?q=results_terraform%2FASG_instance_refresh.png) |
| **EC2 Instances & Bastion** | 3 Running (`3/3` checks), `IMDSv2: Required` | [terraform/ec2.tf](https://www.google.com/search?q=terraform%2Fec2.tf) · [terraform/ami.tf](https://www.google.com/search?q=terraform%2Fami.tf) | [EC2\_instances.png](https://www.google.com/search?q=results_terraform%2FEC2_instances.png) · [Bastion\_instance.png](https://www.google.com/search?q=results_terraform%2FBastion_instance.png) · [EC2\_1a.png](https://www.google.com/search?q=results_terraform%2FEC2_1a.png) · [EC2\_1b.png](https://www.google.com/search?q=results_terraform%2FEC2_1b.png) |
| **Security Group Chaining** | Private EC2 accepts ALB `:80` & Bastion `:22` only | [terraform/security\_groups.tf](https://www.google.com/search?q=terraform%2Fsecurity_groups.tf) | [Security\_groups.png](https://www.google.com/search?q=results_terraform%2FSecurity_groups.png) · [SG\_LB.png](https://www.google.com/search?q=results_terraform%2FSG_LB.png) · [SG\_bastion.png](https://www.google.com/search?q=results_terraform%2FSG_bastion.png) · [SG\_EC2.png](https://www.google.com/search?q=results_terraform%2FSG_EC2.png) |
| **IAM Role & SSM Session Manager** | `AmazonSSMManagedInstanceCore`, Online & Connected | [terraform/iam.tf](https://www.google.com/search?q=terraform%2Fiam.tf) | [IAM\_role.png](https://www.google.com/search?q=results_terraform%2FIAM_role.png) · [EC2\_1a\_connected\_SSM.png](https://www.google.com/search?q=results_terraform%2FEC2_1a_connected_SSM.png) · [EC2\_1b\_connected\_SSM.png](https://www.google.com/search?q=results_terraform%2FEC2_1b_connected_SSM.png) |

### 5. Expandable Screenshot Galleries

&lt;details&gt;
&lt;summary&gt;&lt;strong&gt;Networking, Subnets &amp; Routing Gallery (8 screenshots)&lt;/strong&gt;&lt;/summary&gt;

- **Subnets (2 Public, 2 Private across 2 AZs)** — [Subnets.png](https://www.google.com/search?q=results_terraform%2FSubnets.png)  
  [Subnets](https://www.google.com/search?q=results_terraform%2FSubnets.png)
- **Internet Gateway (Attached to VPC)** — [IGW.png](https://www.google.com/search?q=results_terraform%2FIGW.png)  
  [Internet Gateway](https://www.google.com/search?q=results_terraform%2FIGW.png)
- **NAT Gateway (Available in `public_1`)** — [NAT.png](https://www.google.com/search?q=results_terraform%2FNAT.png)  
  [NAT Gateway](https://www.google.com/search?q=results_terraform%2FNAT.png)
- **Elastic IP Allocation & NAT Association** — [Elastic\_ip.png](https://www.google.com/search?q=results_terraform%2FElastic_ip.png) · [Elastic\_ip2.png](https://www.google.com/search?q=results_terraform%2FElastic_ip2.png)  
  [Elastic IP List](https://www.google.com/search?q=results_terraform%2FElastic_ip.png)  
  [Elastic IP Details](https://www.google.com/search?q=results_terraform%2FElastic_ip2.png)
- **Public Route Table (`0.0.0.0/0 -> IGW`)** — [RT\_public.png](https://www.google.com/search?q=results_terraform%2FRT_public.png)  
  [Public Route Table](https://www.google.com/search?q=results_terraform%2FRT_public.png)
- **Private Route Table — `private_1` (`0.0.0.0/0 -> NAT`)** — [RT\_private1.png](https://www.google.com/search?q=results_terraform%2FRT_private1.png)  
  [Private Route Table 1](https://www.google.com/search?q=results_terraform%2FRT_private1.png)
- **Private Route Table — `private_2` (`0.0.0.0/0 -> NAT`)** — [RT\_private2.png](https://www.google.com/search?q=results_terraform%2FRT_private2.png)  
  [Private Route Table 2](https://www.google.com/search?q=results_terraform%2FRT_private2.png)

&lt;/details&gt;

&lt;details&gt;
&lt;summary&gt;&lt;strong&gt;Compute, Load Balancing &amp; Auto Scaling Gallery (8 screenshots)&lt;/strong&gt;&lt;/summary&gt;

- **Running EC2 Instances (All `3/3` Status Checks Passed)** — [EC2\_instances.png](https://www.google.com/search?q=results_terraform%2FEC2_instances.png)  
  [EC2 Instances Overview](https://www.google.com/search?q=results_terraform%2FEC2_instances.png)
- **Bastion Host (`public_1`, `t3.micro`, `IMDSv2: Required`)** — [Bastion\_instance.png](https://www.google.com/search?q=results_terraform%2FBastion_instance.png)  
  [Bastion Instance](https://www.google.com/search?q=results_terraform%2FBastion_instance.png)
- **Private App Instance — `ap-south-1a` (No Public IP, SSM Role, `IMDSv2: Required`)** — [EC2\_1a.png](https://www.google.com/search?q=results_terraform%2FEC2_1a.png)  
  [Private EC2 1a](https://www.google.com/search?q=results_terraform%2FEC2_1a.png)
- **Private App Instance — `ap-south-1b` (No Public IP, SSM Role, `IMDSv2: Required`)** — [EC2\_1b.png](https://www.google.com/search?q=results_terraform%2FEC2_1b.png)  
  [Private EC2 1b](https://www.google.com/search?q=results_terraform%2FEC2_1b.png)
- **Launch Template (`t3.micro`, AL2023 AMI, `private-ec2-sg`)** — [Launch\_template.png](https://www.google.com/search?q=results_terraform%2FLaunch_template.png)  
  [Launch Template](https://www.google.com/search?q=results_terraform%2FLaunch_template.png)
- **Auto Scaling Group (`2–4` Capacity, Balanced Across 2 AZs)** — [ASG.png](https://www.google.com/search?q=results_terraform%2FASG.png)  
  [Auto Scaling Group](https://www.google.com/search?q=results_terraform%2FASG.png)
- **Application Load Balancer (`cloudops-lab-alb`, HTTP:80 Listener)** — [LB.png](https://www.google.com/search?q=results_terraform%2FLB.png)  
  [Application Load Balancer](https://www.google.com/search?q=results_terraform%2FLB.png)
- **Target Group (`cloudops-lab-tg`, `2/2` Healthy Targets)** — [TG.png](https://www.google.com/search?q=results_terraform%2FTG.png)  
  [Target Group](https://www.google.com/search?q=results_terraform%2FTG.png)

&lt;/details&gt;

&lt;details&gt;
&lt;summary&gt;&lt;strong&gt;Security Groups &amp; IAM / SSM Gallery (6 screenshots)&lt;/strong&gt;&lt;/summary&gt;

- **Security Groups Overview** — [Security\_groups.png](https://www.google.com/search?q=results_terraform%2FSecurity_groups.png)  
  [Security Groups Overview](https://www.google.com/search?q=results_terraform%2FSecurity_groups.png)
- **ALB Security Group (Inbound HTTP `:80`)** — [SG\_LB.png](https://www.google.com/search?q=results_terraform%2FSG_LB.png)  
  [ALB Security Group](https://www.google.com/search?q=results_terraform%2FSG_LB.png)
- **Bastion Security Group (Inbound SSH `:22`)** — [SG\_bastion.png](https://www.google.com/search?q=results_terraform%2FSG_bastion.png)  
  [Bastion Security Group](https://www.google.com/search?q=results_terraform%2FSG_bastion.png)
- **Private EC2 Security Group (Chained from ALB SG & Bastion SG Only)** — [SG\_EC2.png](https://www.google.com/search?q=results_terraform%2FSG_EC2.png)  
  [Private EC2 Security Group](https://www.google.com/search?q=results_terraform%2FSG_EC2.png)
- **IAM Role (`AmazonSSMManagedInstanceCore` Attached)** — [IAM\_role.png](https://www.google.com/search?q=results_terraform%2FIAM_role.png)  
  [IAM Role](https://www.google.com/search?q=results_terraform%2FIAM_role.png)
- **SSM Session Manager Connected — `ap-south-1b`** — [EC2\_1b\_connected\_SSM.png](https://www.google.com/search?q=results_terraform%2FEC2_1b_connected_SSM.png)  
  [Private EC2 1b SSM Connected](https://www.google.com/search?q=results_terraform%2FEC2_1b_connected_SSM.png)

&lt;/details&gt;

## Network & Security Design

### VPC & Subnet Allocation (`10.0.0.0/16`)

| Subnet Key | Tier | Availability Zone | CIDR Block | Route Target (`0.0.0.0/0`) | Primary Resources |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `public_1` | Public | `ap-south-1a` | `10.0.0.0/20` | Internet Gateway | ALB, NAT Gateway, Bastion Host |
| `public_2` | Public | `ap-south-1b` | `10.0.16.0/20` | Internet Gateway | ALB |
| `private_1` | Private | `ap-south-1a` | `10.0.128.0/20` | NAT Gateway | ASG EC2 App Servers |
| `private_2` | Private | `ap-south-1b` | `10.0.144.0/20` | NAT Gateway | ASG EC2 App Servers |

### Security Group Matrix

| Security Group | Inbound Rules | Source | Outbound Rules |
| :--- | :--- | :--- | :--- |
| `${project_name}-alb-sg` | TCP `80` (HTTP) | `0.0.0.0/0` | All traffic (`0.0.0.0/0`) |
| `${project_name}-bastion-sg` | TCP `22` (SSH) | Administrator CIDR (see Hardening notes) | All traffic (`0.0.0.0/0`) |
| `${project_name}-private-ec2-sg` | TCP `80` (HTTP), TCP `22` (SSH) | `alb-sg` (port 80), `bastion-sg` (port 22) | All traffic (`0.0.0.0/0`) |

## Project Structure

```text
aws-ha-vpc-alb-bastion-ssm/
├── terraform/
│   ├── versions.tf          # Terraform (~> 1.7) and AWS provider (~> 5.0) version constraints
│   ├── provider.tf          # AWS provider region configuration
│   ├── variables.tf         # Input variable declarations and defaults
│   ├── terraform.tfvars     # Environment-specific variable values (admin_ip_cidr)
│   ├── main.tf              # VPC, for_each subnets, IGW, public & private route tables
│   ├── nat_gateway.tf       # Elastic IP and NAT Gateway in public_1
│   ├── security_groups.tf   # Tiered security groups (ALB, Bastion, Private EC2)
│   ├── iam.tf               # IAM Role, AmazonSSMManagedInstanceCore attachment, Instance Profile
│   ├── ami.tf               # Dynamic data source for latest Amazon Linux 2023 AMI
│   ├── ec2.tf               # Public Bastion Host (t3.micro)
│   ├── launch_template.tf   # App server Launch Template with IMDSv2 Nginx dashboard user_data
│   ├── asg.tf               # Multi-AZ Auto Scaling Group (min 2, desired 2, max 4)
│   ├── alb.tf               # Internet-facing ALB, HTTP Target Group, and Port 80 Listener
│   └── outputs.tf           # Exported VPC ID, VPC CIDR, and ALB DNS name
├── results_terraform/       # Verified AWS Console & live deployment screenshots (.png)
├── deployment-and-validation.md
├── security.md
├── screenshots.md
├── .gitignore
└── README.md
```

> **Repository Hygiene Note**: Ensure `*.tfstate`, `*.tfstate.*`, `.terraform/`, and sensitive `.tfvars` files are listed in [.gitignore](https://www.google.com/search?q=.gitignore) and never committed to version control.

## Prerequisites

- **Terraform** `~> 1.7` installed locally
- **AWS CLI** configured with credentials having permissions for VPC, EC2, Auto Scaling, ELB, and IAM
- An existing **EC2 Key Pair** named `demo1-bastion-key` in `ap-south-1` (or update `key_name` in [terraform/ec2.tf](https://www.google.com/search?q=terraform%2Fec2.tf) and [terraform/launch\_template.tf](https://www.google.com/search?q=terraform%2Flaunch_template.tf))

## Deployment Guide

1. **Clone the repository and navigate into the Terraform directory**

   ```bash
   git clone https://github.com/arshadahmedakula/aws-ha-vpc-alb-bastion-ssm.git
   cd aws-ha-vpc-alb-bastion-ssm/terraform
   ```

2. **Configure variables**

   Update [terraform/terraform.tfvars](https://www.google.com/search?q=terraform%2Fterraform.tfvars) with your public IPv4 address:

   ```hcl
   admin_ip_cidr = "<YOUR_PUBLIC_IP>/32"
   ```

3. **Initialize, format-check, and validate**

   ```bash
   terraform init
   terraform fmt -check
   terraform validate
   ```

4. **Review the execution plan**

   ```bash
   terraform plan -out=tfplan
   ```

5. **Apply the infrastructure**

   ```bash
   terraform apply tfplan
   ```

6. **Retrieve the application endpoint**

   ```bash
   terraform output alb_dns_name
   ```

## Verification & Resilience Testing

### 1. Multi-AZ Load Balancing Verification

Open `http://<alb_dns_name>` in your browser (or run repeated `curl` requests) and refresh several times. The Nginx status page dynamically displays the serving **Availability Zone** (`ap-south-1a` / `ap-south-1b`) and **EC2 Instance ID**, confirming round-robin distribution across private subnets.

### 2. Self-Healing & Rolling Update Validation

- **Failover Test**: Terminate one running private EC2 instance; traffic continues serving uninterrupted from the remaining AZ while the ASG provisions a replacement that passes `/` health checks and rejoins `cloudops-lab-tg`.
- **Instance Refresh Test**: Trigger an ASG Instance Refresh after updating [terraform/launch\_template.tf](https://www.google.com/search?q=terraform%2Flaunch_template.tf) to perform a rolling replacement across both Availability Zones without downtime.

### 3. Keyless Private Instance Access (AWS SSM)

Connect directly to a private application server without opening SSH or jumping through the Bastion host:

```bash
aws ssm start-session --target <private-instance-id> --region ap-south-1
```

## Terraform Inputs & Outputs

### Inputs ([terraform/variables.tf](https://www.google.com/search?q=terraform%2Fvariables.tf))

| Name | Description | Type | Default | Required |
| :--- | :--- | :--- | :--- | :--- |
| `aws_region` | AWS region where infrastructure will be deployed | `string` | `"ap-south-1"` | No |
| `project_name` | Prefix used for naming and tagging AWS resources | `string` | `"aws-two-az-cloudops-lab"` | No |
| `vpc_cidr` | CIDR block for the custom VPC | `string` | `"10.0.0.0/16"` | No |
| `admin_ip_cidr` | Public IP CIDR allowed to access the Bastion host via SSH | `string` | n/a | Yes |

### Outputs ([terraform/outputs.tf](https://www.google.com/search?q=terraform%2Foutputs.tf))

| Name | Description |
| :--- | :--- |
| `vpc_id` | ID of the created VPC |
| `vpc_cidr` | CIDR block of the created VPC |
| `alb_dns_name` | Public DNS name of the Application Load Balancer |

## Architectural Trade-Offs & Production Hardening Roadmap

This lab intentionally balances production architecture patterns with sandbox cost control. For a full production rollout, the following enhancements are planned:

- **Eliminate Single-AZ NAT Dependency**: Provision one NAT Gateway per Availability Zone (`public_1` and `public_2`). Dedicated per-subnet private route tables are already in place via `for_each`, making this upgrade low-friction.
- **Remote State & Locking**: Migrate from local Terraform state to an encrypted **Amazon S3** backend with **DynamoDB** state locking (or S3 native locking) for team collaboration.
- **HTTPS / TLS Termination**: Provision an **AWS Certificate Manager (ACM)** certificate, add a Port `443` HTTPS listener on the ALB, and redirect HTTP (`80`) to HTTPS (`443`).
- **Tighten Bastion Ingress & Parameterize Names**: Bind `bastion` security group SSH ingress directly to `[var.admin_ip_cidr]` (or decommission the Bastion entirely in favor of SSM Session Manager) and parameterize `key_name` and ALB/Target Group names via variables.
- **CI/CD & Policy-as-Code**: Integrate GitHub Actions workflows running `terraform fmt`, `terraform validate`, `tflint`, and `checkov` / `tfsec` security scans on pull requests, alongside Target Tracking scaling policies on CPU/request count.

## Cleanup

To prevent ongoing AWS charges (NAT Gateway, Application Load Balancer, Elastic IP, and EC2 instances), destroy all provisioned resources from the `terraform/` directory when finished:

```bash
cd terraform
terraform destroy
```

## Author

**Arshad Ahmed**  
Cloud / DevOps Engineer  
[GitHub Profile](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Farshadahmedakula) · [LinkedIn Profile] · [Email]