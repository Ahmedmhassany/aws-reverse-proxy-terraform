terraform {
  backend "s3" {
    bucket       = "ahmed-aws-reverse-proxy-tfstate-618158386122-eu-north-1"
    key          = "reverse-proxy/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
