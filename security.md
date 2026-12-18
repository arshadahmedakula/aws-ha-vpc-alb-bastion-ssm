# Security design

## Security groups

The environment uses separate security groups for each tier.

| Group | Inbound rules | Purpose |
|---|---|---|
| ALB security group | HTTP 80 from `0.0.0.0/0` | Exposes only the load balancer to web clients |
| Application security group | HTTP 8080 from ALB SG; SSH 22 from bastion SG | Prevents direct public access to application instances |
| Bastion security group | SSH 22 from one trusted administrator IP | Restricts administrative entry point |

Security-group references—not broad CIDR rules—are used for the ALB-to-application and bastion-to-application flows.

## Systems Manager

An EC2 instance profile with `AmazonSSMManagedInstanceCore` enables SSM Agent registration and Session Manager access. This provides a managed administrative path to a private instance and does not require an inbound SSH rule from the internet.

## Public repository hygiene

This repository must never include:

- AWS access keys, secret keys, session tokens, or private keys
- Unredacted account IDs or personally identifying data
- Active public IP addresses, private IP addresses, hostnames, or live load-balancer DNS names
- Configuration files containing credentials

Only redacted screenshots belong in `assets/screenshots/`.
