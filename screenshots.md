
# AWS Architecture and Deployment Evidence

This directory contains visual evidence of the AWS Two-AZ High-Availability CloudOps Lab, covering network architecture, infrastructure configuration, security, connectivity, and application validation.

## 1. VPC Architecture

![VPC Overview](screenshots/VPC.png)

![Overall Architecture](screenshots/Architecture.png)

## 2. Subnets and Routing

![Subnets](screenshots/subnets.png)

![Route Tables](screenshots/routetables.png)

![Public Route Table](screenshots/Public_RT.png)

![Private Route Table AZ1](screenshots/Private_1_RT.png)

![Private Route Table AZ2](screenshots/Private_2_RT.png)

## 3. Internet Gateway and NAT Gateway

![Internet Gateway](screenshots/IGW.png)

![NAT Gateway](<screenshots/NAT gateway.png>)

## 4. Load Balancer and Target Group

![Application Load Balancer](screenshots/LoadBalancer.png)

![Target Group](screenshots/Target_Group.png)

## 5. EC2 and Auto Scaling

![EC2 Instances](screenshots/EC2_instances.png)

![Auto Scaling Group](screenshots/AutoScaling_group.png)

![Private EC2 Instance AZ1](screenshots/Private_1_ec2.png)

![Private EC2 Instance AZ2](screenshots/Private_2_ec2.png)

## 6. Security and IAM

![ALB Security Group](screenshots/ALB_SG.png)

![EC2 Security Group](screenshots/EC2_SG.png)

![Bastion Security Group](screenshots/Bastion_SG.png)

![IAM Role](<screenshots/IAM role.png>)

## 7. Bastion Host and SSH Connectivity

![Bastion EC2](screenshots/Bastion_ec2.png)

![SSH into EC2](<screenshots/SSH into ec21.png>)

![SSH EC2](screenshots/SSH_ec2.png)

## 8. AWS Systems Manager (SSM)

![SSM Configuration](screenshots/SSM.png)

![SSM to EC2](<screenshots/SSM to ec2.png>)

![SSM Session 1](<screenshots/SSM to ec2_(1).png>)

![SSM Session 2](<screenshots/SSM to ec2_(2).png>)

![SSM Session 3](<screenshots/SSM to ec2_(3).png>)

![SSM EC2 Connectivity](<screenshots/SSMto ec2.png>)

## 9. Application Validation Results

![Application Validation 1](screenshots/Result_1.png)

![Application Validation 2](screenshots/Result_2.png)
