# Lambda function
resource "aws_lambda_function" "main" {
  filename         = var.filename
  function_name    = "${var.name}-${var.function_name}"
  role            = aws_iam_role.lambda_role.arn
  handler         = var.handler
  runtime         = var.runtime
  timeout         = var.timeout
  memory_size     = var.memory_size
  description     = var.description

  environment {
    variables = var.environment_variables
  }

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_basic_execution,
    aws_cloudwatch_log_group.lambda
  ]

  tags = var.tags
}

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.name}-${var.function_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# MSK Event Source Mapping (if MSK cluster ARN is provided)
resource "aws_lambda_event_source_mapping" "msk_trigger" {
  count = var.msk_cluster_arn != null ? 1 : 0

  event_source_arn = var.msk_cluster_arn
  function_name    = aws_lambda_function.main.arn
  topics           = var.msk_topics
  starting_position = var.msk_starting_position
  batch_size       = var.msk_batch_size
  maximum_batching_window_in_seconds = var.msk_maximum_batching_window

  depends_on = [
    aws_lambda_function.main
  ]
}
