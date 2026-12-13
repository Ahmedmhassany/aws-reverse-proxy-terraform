# The bucket name is not stored in the repo because it contains the AWS account ID.
# Pass it at init time: terraform init -backend-config=backend.hcl (see backend.hcl.example).
terraform {
  backend "s3" {
    key          = "reverse-proxy/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
