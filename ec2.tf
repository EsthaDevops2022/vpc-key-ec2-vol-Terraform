// EC2 instance code

resource "aws_instance" "server" {
  ami                    = "ami-045269a1f5c90a6a0"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public1.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = aws_key_pair.publickey.key_name
  user_data              = file("setup.sh")
  tags = {
    Name = "utc-server"
    env  = "dev"
  }

}

// ebs volume
resource "aws_ebs_volume" "utc-ebs" {
  availability_zone = aws_instance.server.availability_zone
  size              = 20

  tags = {
    Name = "utc-volume"
  }
}

// volume attachment
resource "aws_volume_attachment" "ebs_att" {
  device_name = "/dev/sdb"
  volume_id   = aws_ebs_volume.utc-ebs.id
  instance_id = aws_instance.server.id
}
