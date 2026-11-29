terraform {
  backend "s3" {
    bucket       = "w7-es-terr-bucket"
    key          = "week7-repeat/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = false
  }
}