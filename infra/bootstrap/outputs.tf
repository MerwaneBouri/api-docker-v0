output "ecr_repository_url" {
  value = aws_ecr_repository.api.repository_url
}

output "github_oidc_role_arn" {
  value = aws_iam_role.github_actions_ecr.arn
}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}