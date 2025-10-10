output "codedeploy_app_name" {
  description = "Name of the CodeDeploy application"
  value       = aws_codedeploy_app.main.name
}

output "codedeploy_app_arn" {
  description = "ARN of the CodeDeploy application"
  value       = aws_codedeploy_app.main.arn
}

output "deployment_group_name" {
  description = "Name of the deployment group"
  value       = aws_codedeploy_deployment_group.main.deployment_group_name
}

output "deployment_group_arn" {
  description = "ARN of the deployment group"
  value       = aws_codedeploy_deployment_group.main.arn
}

output "service_role_arn" {
  description = "ARN of the CodeDeploy service role"
  value       = aws_iam_role.codedeploy_service_role.arn
}

output "agent_role_arn" {
  description = "ARN of the CodeDeploy agent role"
  value       = var.create_agent_role ? aws_iam_role.codedeploy_agent_role[0].arn : null
}

output "agent_instance_profile_arn" {
  description = "ARN of the CodeDeploy agent instance profile"
  value       = var.create_agent_role ? aws_iam_instance_profile.codedeploy_agent[0].arn : null
}
