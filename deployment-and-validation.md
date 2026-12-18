# Deployment and validation notes

## Core configuration

The environment used a custom VPC in `ap-south-1` with two public and two private subnets. An Internet Gateway provided public-subnet connectivity, and a NAT Gateway provided outbound connectivity for private resources.

The Application Load Balancer was deployed to both public subnets. It listened on HTTP port 80 and forwarded requests to an instance target group on HTTP port 8080. The Auto Scaling Group placed application instances across both private subnets.

## Application deployment performed in the lab

The following commands represent the manual NGINX setup used for validation. Substitute the page text as appropriate for each server.

```bash
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx

sudo sed -i \
  's/listen 80 default_server;/listen 8080 default_server;/; s/listen \[::\]:80 default_server;/listen [::]:8080 default_server;/' \
  /etc/nginx/sites-available/default

sudo systemctl restart nginx
echo '<h1>Hello from private application server</h1>' | sudo tee /var/www/html/index.html
curl http://localhost:8080
```

## Bastion-host connection

The bastion host allowed SSH only from a trusted administrator IP. Private application servers allowed SSH only from the bastion security group.

Example connection pattern:

```bash
ssh -A -i /path/to/key.pem \
  -J ubuntu@BASTION_PUBLIC_IP \
  ubuntu@PRIVATE_INSTANCE_IP
```

Do not commit private keys, IP addresses, account identifiers, or terminal screenshots containing credentials.

## SSM setup and validation

The SSM-managed private instance used an instance profile with the AWS-managed `AmazonSSMManagedInstanceCore` policy. The SSM Agent was enabled and verified, then Session Manager was used to access the instance without opening SSH to the internet.

The NGINX service was validated from the SSM session with:

```bash
systemctl status nginx
curl http://localhost:8080
```

## End-to-end validation

The target group showed two healthy targets, one in each Availability Zone. Opening the ALB DNS name in a browser returned responses from both private servers on repeated requests, demonstrating successful ALB-to-target routing.
