terraform {
  backend "s3" {
    bucket       = "api-docker-v0-tfstate-264524063905"
    key          = "bootstrap/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}