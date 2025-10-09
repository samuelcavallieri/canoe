# Lambda function for Kafka consumer
resource "aws_lambda_function" "kafka_consumer" {
  filename         = "lambda-kafka-consumer.zip"
  function_name    = "${local.name}-kafka-consumer"
  role            = aws_iam_role.lambda_role.arn
  handler         = "index.handler"
  runtime         = "nodejs18.x"
  timeout         = 60
  memory_size     = 256

  environment {
    variables = {
      LOG_LEVEL = "INFO"
    }
  }

  tags = local.common_tags
}

# Lambda function code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "../lambda/kafka-consumer"
  output_path = "lambda-kafka-consumer.zip"
}

# MSK Event Source Mapping
resource "aws_lambda_event_source_mapping" "kafka_trigger" {
  event_source_arn = aws_msk_cluster.main.arn
  function_name    = aws_lambda_function.kafka_consumer.arn
  topics           = ["events"]
  starting_position = "LATEST"
  batch_size       = 10
  maximum_batching_window_in_seconds = 5

  depends_on = [
    aws_lambda_function.kafka_consumer,
    aws_msk_topic.events
  ]
}

# CloudWatch Log Group for Lambda
resource "aws_cloudwatch_log_group" "lambda_kafka_consumer" {
  name              = "/aws/lambda/${aws_lambda_function.kafka_consumer.function_name}"
  retention_in_days = 7

  tags = local.common_tags
}
