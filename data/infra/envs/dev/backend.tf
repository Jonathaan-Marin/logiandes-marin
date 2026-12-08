terraform {
  backend "s3" {
    key          = "logiandes/data/dev/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true
  }
}

