# Screenshot evidence guide

Use only redacted images in this repository. Suggested filenames:

| Filename | Evidence |
|---|---|
| `01-vpc-overview.png` | VPC and resource map |
| `02-subnets.png` | Four-subnet, two-AZ layout |
| `03-routing.png` | Public and private route tables |
| `04-alb-targets.png` | Healthy ALB target group |
| `05-autoscaling.png` | Auto Scaling capacity and private subnet placement |
| `06-security-groups.png` | ALB, application, and bastion security segmentation |
| `07-bastion-access.png` | SSH access through bastion—command redacted |
| `08-ssm-session.png` | Successful Session Manager session |
| `09-application-validation.png` | Browser responses from both private targets |

Before adding an image, blur or crop account IDs, IP addresses, DNS names, usernames, local paths, device names, session IDs, and all credentials. Never publish terminal output containing EC2 instance-profile credentials, even if they are expired.
