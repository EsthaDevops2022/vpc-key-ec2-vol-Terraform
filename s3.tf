resource "aws_s3_bucket" "s3" {
  bucket = "w7-es-repeat-bucket"

  tags = {
    Name        = "My bucket"
    Environment = "Dev"
  }
}