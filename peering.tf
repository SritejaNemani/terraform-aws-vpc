resource "aws_vpc_peering_connection" "default" {
  count = var.is_peering_required ? 1:0      # we have setup count so the aws_vpc_perring_connection.default is a list - used in in line #31 
  # peer_owner_id = var.peer_owner_id    - # will use this if peering between different AWS Account

  peer_vpc_id   = data.aws_vpc.default.id # Acceptor / Target VPC - here it is the default VPC 

  vpc_id        = aws_vpc.main.id # Requester VPC

  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = merge(
    local.common_tags,
    {
        Name = "${var.project}-${var.environment}-default"
    }
  )
}

resource "aws_route" "public_peering" {
  count = var.is_peering_required ? 1:0
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block             #check arguments in datasources to find exact like .id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id    #aws_vpc_peering_connection.default is list so should e accessed by count.index
}

resource "aws_route" "private_peering" {
  count = var.is_peering_required ? 1:0
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block               #check arguments in datasources to find exact like .id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

resource "aws_route" "database_peering" {
  count = var.is_peering_required ? 1:0
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block                    #check arguments in datasources to find exact like .id
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

resource "aws_route" "default_peering" {
  count = var.is_peering_required ? 1:0
  route_table_id            = data.aws_route_table.default.id
  destination_cidr_block    = var.vpc_cidr                              #  here desatination is our roboshop VPC - so we will take VPC CIDR
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}
