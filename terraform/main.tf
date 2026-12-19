# --------------------------------
# VPC
# --------------------------------

resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = {
    Name      = "${var.project_name}-vpc"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}


# --------------------------------
# Subnet Configuration
# --------------------------------

locals {
  subnets = {
    public_1 = {
      cidr_block = "10.0.0.0/20"
      az         = "ap-south-1a"
      public     = true
    }

    public_2 = {
      cidr_block = "10.0.16.0/20"
      az         = "ap-south-1b"
      public     = true
    }

    private_1 = {
      cidr_block = "10.0.128.0/20"
      az         = "ap-south-1a"
      public     = false
    }

    private_2 = {
      cidr_block = "10.0.144.0/20"
      az         = "ap-south-1b"
      public     = false
    }
  }
}


# --------------------------------
# Subnets
# --------------------------------

resource "aws_subnet" "main" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.public

  tags = {
    Name      = "${var.project_name}-${each.key}"
    Type      = each.value.public ? "Public" : "Private"
    ManagedBy = "Terraform"
  }
}
# --------------------------------
# Internet Gateway
# --------------------------------

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "${var.project_name}-igw"
    ManagedBy = "Terraform"
  }
}
# --------------------------------
# Public Route Table
# --------------------------------

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "${var.project_name}-public-rt"
    Type      = "Public"
    ManagedBy = "Terraform"
  }
}


# --------------------------------
# Public Route
# --------------------------------

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}


# --------------------------------
# Public Subnet Associations
# --------------------------------

resource "aws_route_table_association" "public" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet if subnet.public
  }

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.public.id
}
# =====================================
# Private Route Tables
# =====================================

resource "aws_route_table" "private" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet if !subnet.public
  }

  vpc_id = aws_vpc.main.id

  tags = {
    Name      = "${var.project_name}-${each.key}-private-rt"
    Type      = "Private"
    ManagedBy = "Terraform"
  }
}

# =====================================
# Private Subnet Associations
# =====================================

resource "aws_route_table_association" "private" {
  for_each = {
    for key, subnet in local.subnets :
    key => subnet if !subnet.public
  }

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}

# =====================================
# Private Internet Routes via NAT
# =====================================

resource "aws_route" "private_nat" {
  for_each = aws_route_table.private

  route_table_id         = each.value.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}