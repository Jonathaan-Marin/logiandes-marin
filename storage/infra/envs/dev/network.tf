data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "storage" {
  cidr_block           = "10.4.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "logiandes-storage-vpc"
  }
}

resource "aws_internet_gateway" "storage" {
  vpc_id = aws_vpc.storage.id
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.storage.id
  cidr_block              = "10.4.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "logiandes-storage-public"
  }
}

resource "aws_subnet" "private" {
  count = 3

  vpc_id                  = aws_vpc.storage.id
  cidr_block              = cidrsubnet("10.4.0.0/16", 8, 11 + count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "logiandes-storage-private-${count.index + 1}"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.storage.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.storage.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "storage" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id

  depends_on = [aws_internet_gateway.storage]
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.storage.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.storage.id
  }
}

resource "aws_route_table_association" "private" {
  count = 3

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.storage.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}
