
# AWS Architecture and Deployment Evidence

This directory contains screenshots documenting the architecture, configuration, security, connectivity, and validation of the AWS Two-AZ High-Availability CloudOps Lab.

## 1. VPC Architecture

### VPC Overview
![VPC Overview](screenshots/VPC.png)

### Overall Architecture
![Architecture](screenshots/Architecture.png)

## 2. Subnets and Routing

### Subnet Configuration
![Subnets](screenshots/subnets.png)

### Route Tables Overview
![Route Tables](screenshots/routetables.png)

### Public Route Table
![Public Route Table](screenshots/Public_RT.png)

### Private Route Tables
![Private Route Table 1](screenshots/Private_1_RT.png)

![Private Route Table 2](screenshots/Private_2_RT.png)

## 3. Internet Gateway and NAT Gateway

### Internet Gateway
![Internet Gateway](screenshots/IGW.png)

### NAT Gateway
![NAT Gateway](<screenshots/NAT gateway.png>)

## 4. Load Balancer and Target Group

### Application Load Balancer
![Load Balancer](screenshots/LoadBalancer.png)

### Target Group
![Target Group](screenshots/Target_Group.png)

## 5. EC2 and Auto Scaling

### EC2 Instances
![EC2 Instances](screenshots/EC2_instances.png)

### Auto Scaling Group
![Auto Scaling Group](screenshots/AutoScaling_group.png)

### Private EC2 Instances
![Private EC2 Instance 1](screenshots/Private_1_ec2.png)

![Private EC2 Instance 2](screenshots/Private_2_ec2.png)

## 6. Security and IAM

### Load Balancer Security Group
![ALB Security Group](screenshots/ALB_SG.png)

### EC2 Security Group
![EC2 Security Group](screenshots/EC2_SG.png)

### Bastion Security Group
![Bastion Security Group](screenshots/Bastion_SG.png)

### IAM Role
![IAM Role](screenshots/IAM_role.png)

## 7. Bastion Host and SSH Connectivity

### Bastion EC2 Instance
![Bastion EC2](screenshots/Bastion_ec2.png)

### SSH Connectivity
![SSH into EC2](<screenshots/SSH into ec21.png>)

![SSH EC2](screenshots/SSH_ec2.png)

## 8. AWS Systems Manager (SSM)

### SSM Configuration
![SSM](screenshots/SSM.png)

### SSM Session Connectivity
![SSM to EC2](<screenshots/SSM to ec2.png>)

![SSM to EC2 - Session 1](<screenshots/SSM to ec2_(1).png>)

![SSM to EC2 - Session 2](<screenshots/SSM to ec2_(2).png>)

![SSM to EC2 - Session 3](<screenshots/SSM to ec2_(3).png>)

![SSM EC2 Connectivity](<screenshots/SSMto ec2.png>)

## 9. Application Validation Results

### Validation Result 1
![Application Validation 1](screenshots/Result_1.png)

### Validation Result 2
![Application Validation 2](screenshots/Result_2.png)
