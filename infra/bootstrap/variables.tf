variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "repo_name" {
  type    = string
  default = "api-docker-v0"
}

variable "github_repo" {
  description = "Format owner/repo pour restreindre le token OIDC"
  type        = string
}