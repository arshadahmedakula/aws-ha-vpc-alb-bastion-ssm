# Terraform Deployment Results

This document indexes the AWS Console evidence captured after deploying the **AWS Two-AZ High-Availability Web Tier** with Terraform in `ap-south-1`.

> **Before publishing:** redact AWS account numbers, ARNs, instance IDs, VPC/subnet/security-group IDs, public IP addresses, and ALB DNS names from every screenshot. Do not publish evidence while it contains live infrastructure identifiers.

## Validation summary

The deployment evidence confirms:

- A custom VPC with public and private subnets across two Availability Zones
- Public and private route tables, an Internet Gateway, and NAT Gateway connectivity
- An internet-facing Application Load Balancer listening on HTTP port 80
- Two healthy target instances distributed across `ap-south-1a` and `ap-south-1b`
- An Auto Scaling Group and launch template serving the private application tier
- NGINX application responses successfully delivered through the ALB
- A bastion host for SSH administration and Systems Manager Session Manager access

## 1. Network foundation

### VPC and subnets

![VPC](results_terraform/VPC.png)

![Subnets](results_terraform/Subnets.png)

### Internet and NAT gateways

![Internet Gateway](results_terraform/IGW.png)

![NAT Gateway](results_terraform/NAT.png)

![Elastic IP](results_terraform/Elastic_ip.png)

![Second Elastic IP view](results_terraform/Elastic_ip2.png)

### Route tables

![Public route table](results_terraform/RT_public.png)

![Private route table — Availability Zone 1](results_terraform/RT_private1.png)

![Private route table — Availability Zone 2](results_terraform/RT_private2.png)

## 2. Application delivery and availability

### Application Load Balancer

![Application Load Balancer](results_terraform/LB.png)

![Load balancer network mapping](results_terraform/LB_map.png)

### Target group health

![Target group](results_terraform/TG.png)

The target group view shows two healthy application targets, one in each Availability Zone.

### Auto Scaling

![Launch template](results_terraform/Launch_template.png)

![Auto Scaling Group](results_terraform/ASG.png)

![Auto Scaling Group instance refresh](results_terraform/ASG_instance_refresh.png)

### Application result

![Application response from Availability Zone 1](results_terraform/Result_1a.png)

![Application response from Availability Zone 2](results_terraform/Result_1b.png)

The NGINX page identifies the serving Availability Zone, confirming that the ALB routes requests to private instances in both zones.

## 3. Compute and access

### EC2 capacity

![EC2 instances](results_terraform/EC2_instances.png)

![Private application instance — Availability Zone 1](results_terraform/EC2_1a.png)

![Private application instance — Availability Zone 2](results_terraform/EC2_1b.png)

### Bastion host

![Bastion instance](results_terraform/Bastion_instance.png)

### Systems Manager Session Manager

![Availability Zone 1 instance connected through SSM](results_terraform/EC2_1a_connected_SSM.png)

![Availability Zone 2 instance connected through SSM](results_terraform/EC2_1b_connected_SSM.png)

## 4. Security and identity

![Security groups](results_terraform/Security_groups.png)

![ALB security group](results_terraform/SG_LB.png)

![Application-instance security group](results_terraform/SG_EC2.png)

![Bastion security group](results_terraform/SG_bastion.png)

![EC2 Systems Manager IAM role](results_terraform/IAM_role.png)

## Notes for reviewers

- The evidence is a point-in-time validation of the lab deployment.
- The Terraform configuration is the source of truth for reproducibility; see [`terraform/`](terraform/).
- The environment includes billable services, notably the ALB, NAT Gateway, Elastic IP, and EC2 instances. Destroy the stack after validation when it is no longer needed.
