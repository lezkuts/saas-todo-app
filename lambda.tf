resource "aws_lambda_function" "todos" {
  function_name    = "${var.project_name}-${var.environment}-todos-function"
  role             = aws_iam_role.lambda_execution_role.arn
  handler          = "index.lambda_handler"
  runtime          = "python3.11"
  timeout          = 10
  filename         = "${path.module}/lambda/todos/index.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda/todos/index.zip")

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.todos.name
    }
  }

  # vpc_config removed - Lambda will reach DynamoDB via AWS network directly

  tags = {
    Name        = "${var.project_name}-${var.environment}-todos-function"
    Environment = var.environment
    Project     = var.project_name
  }
}