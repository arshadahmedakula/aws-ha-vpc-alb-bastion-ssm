# Launch Template for Application Servers

resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_name}-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  key_name = "demo1-bastion-key"

  vpc_security_group_ids = [
    aws_security_group.private_ec2.id
  ]

  user_data = base64encode(<<-EOF
  #!/bin/bash

  dnf install -y nginx

  systemctl enable nginx
  systemctl start nginx

  TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

  AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    http://169.254.169.254/latest/meta-data/placement/availability-zone)

  INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
    http://169.254.169.254/latest/meta-data/instance-id)

  cat > /usr/share/nginx/html/index.html <<HTML
  <!DOCTYPE html>
  <html>
  <head>
    <title>AWS CloudOps | High Availability Lab</title>

    <meta name="viewport" content="width=device-width, initial-scale=1">

    <style>
      * {
        box-sizing: border-box;
      }

      body {
        margin: 0;
        font-family: Arial, sans-serif;
        background: linear-gradient(135deg, #0f172a, #172554, #312e81);
        color: white;
        min-height: 100vh;
        display: flex;
        justify-content: center;
        align-items: center;
        padding: 25px;
      }

      .container {
        width: 100%;
        max-width: 850px;
        text-align: center;
      }

      .header {
        margin-bottom: 35px;
      }

      .header h1 {
        font-size: 34px;
        margin-bottom: 10px;
      }

      .header p {
        color: #cbd5e1;
        font-size: 15px;
      }

      .card {
        background: rgba(255,255,255,0.09);
        border: 1px solid rgba(255,255,255,0.18);
        border-radius: 20px;
        padding: 35px;
        backdrop-filter: blur(15px);
        box-shadow: 0 15px 45px rgba(0,0,0,0.3);
      }

      .badge {
        display: inline-block;
        background: #16a34a;
        color: white;
        padding: 9px 20px;
        border-radius: 30px;
        font-size: 13px;
        font-weight: bold;
        margin-bottom: 20px;
      }

      .zone {
        font-size: 32px;
        color: #38bdf8;
        font-weight: bold;
        margin: 15px 0;
      }

      .details {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 15px;
        margin-top: 30px;
      }

      .detail-box {
        background: rgba(255,255,255,0.08);
        padding: 20px;
        border-radius: 12px;
        overflow-wrap: anywhere;
      }

      .detail-box h3 {
        color: #fbbf24;
        font-size: 14px;
      }

      .detail-box p {
        font-size: 15px;
      }

      .footer {
        margin-top: 30px;
        color: #94a3b8;
        font-size: 13px;
      }

      @media (max-width: 600px) {
        .details {
          grid-template-columns: 1fr;
        }

        .header h1 {
          font-size: 25px;
        }

        .zone {
          font-size: 25px;
        }
      }
    </style>
  </head>

  <body>

    <div class="container">

      <div class="header">
        <h1>☁️ AWS CloudOps Lab</h1>
        <p>Two-AZ High Availability Architecture</p>
      </div>

      <div class="card">

        <div class="badge">● INSTANCE HEALTHY</div>

        <h2>Hello from Private EC2!</h2>

        <p>Successfully serving traffic through</p>

        <h2 style="color:#fbbf24;">
          Application Load Balancer
        </h2>

        <div class="zone">
          $AZ
        </div>

        <p style="color:#cbd5e1;">
          Availability Zone
        </p>

        <div class="details">

          <div class="detail-box">
            <h3>🖥️ EC2 INSTANCE</h3>
            <p>$INSTANCE_ID</p>
          </div>

          <div class="detail-box">
            <h3>🌐 NETWORK</h3>
            <p>Private Subnet</p>
          </div>

          <div class="detail-box">
            <h3>⚖️ LOAD BALANCER</h3>
            <p>Application ALB</p>
          </div>

          <div class="detail-box">
            <h3>🔒 ACCESS</h3>
            <p>Private EC2 Architecture</p>
          </div>

        </div>

      </div>

      <div class="footer">
        AWS Two-AZ High-Availability CloudOps Lab
        <br><br>
        Built with Terraform | AWS | Nginx
      </div>

    </div>

  </body>
  </html>
  HTML

EOF
)

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.project_name}-app-server"
    }
  }
  iam_instance_profile {
  name = aws_iam_instance_profile.ec2_ssm_profile.name
}
}