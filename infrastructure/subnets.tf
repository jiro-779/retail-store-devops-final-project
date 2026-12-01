resource "aws_subnet" "public" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 1}.0/24"
  availability_zone = ["eu-north-1a", "eu-north-1b"][count.index]

  tags = {
    Name = "retail-public-${count.index + 1}"
  }
}

resource "aws_subnet" "private_app" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 11}.0/24"
  availability_zone = ["eu-north-1a", "eu-north-1b"][count.index]

  tags = {
    Name = "retail-private-app-${count.index + 1}"
  }
}

resource "aws_subnet" "private_db" {
  count = 2

  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 21}.0/24"
  availability_zone = ["eu-north-1a", "eu-north-1b"][count.index]

  tags = {
    Name = "retail-private-db-${count.index + 1}"
  }
}