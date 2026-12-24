terraform {
  backend "s3" {
    bucket       = "api-docker-v0-tfstate-264524063905"
    key          = "infra/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}