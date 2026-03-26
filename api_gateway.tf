resource "aws_api_gateway_rest_api" "main" {
    name        = "${var.project_name}-${var.environment}-api"
    description = "API Gateway for ${var.project_name} in ${var.environment}"
    tags = {
        Name        = "${var.project_name}-${var.environment}-api"
        Environment = var.environment
        Project     = var.project_name
    }
}

resource "aws_api_gateway_authorizer" "cognito" {
    name            = "cognito-authorizer"
    rest_api_id     = aws_api_gateway_rest_api.main.id
    type            = "COGNITO_USER_POOLS"
    provider_arns   = [aws_cognito_user_pool.main.arn]
}

resource "aws_api_gateway_resource" "todos" {
    rest_api_id = aws_api_gateway_rest_api.main.id
    parent_id   = aws_api_gateway_rest_api.main.root_resource_id
    path_part   = "todos"
}

resource "aws_api_gateway_resource" "todo" {
    rest_api_id = aws_api_gateway_rest_api.main.id
    parent_id   = aws_api_gateway_resource.todos.id
    path_part   = "{todo_id}"
}

resource "aws_api_gateway_method" "create_todo" {
    rest_api_id   = aws_api_gateway_rest_api.main.id
    resource_id   = aws_api_gateway_resource.todos.id
    http_method   = "POST"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito.id
}

resource "aws_api_gateway_method" "get_todos" {
    rest_api_id   = aws_api_gateway_rest_api.main.id
    resource_id   = aws_api_gateway_resource.todos.id
    http_method   = "GET"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito.id
}

resource "aws_api_gateway_method" "update_todo" {
    rest_api_id   = aws_api_gateway_rest_api.main.id
    resource_id   = aws_api_gateway_resource.todo.id
    http_method   = "PUT"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito.id
}

resource "aws_api_gateway_method" "delete_todo" {
    rest_api_id   = aws_api_gateway_rest_api.main.id
    resource_id   = aws_api_gateway_resource.todo.id
    http_method   = "DELETE"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito.id
}

resource "aws_api_gateway_integration" "create_todo" {
    rest_api_id = aws_api_gateway_rest_api.main.id
    resource_id = aws_api_gateway_resource.todos.id
    http_method = aws_api_gateway_method.create_todo.http_method

    integration_http_method = "POST"
    type                    = "AWS_PROXY"
    uri                     = aws_lambda_function.todos.invoke_arn
}

resource "aws_api_gateway_integration" "get_todos" {
  rest_api_id             = aws_api_gateway_rest_api.main.id
  resource_id             = aws_api_gateway_resource.todos.id
  http_method             = aws_api_gateway_method.get_todos.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.todos.invoke_arn
}

resource "aws_api_gateway_integration" "update_todo" {
  rest_api_id             = aws_api_gateway_rest_api.main.id
  resource_id             = aws_api_gateway_resource.todo.id
  http_method             = aws_api_gateway_method.update_todo.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.todos.invoke_arn
}

resource "aws_api_gateway_integration" "delete_todo" {
  rest_api_id             = aws_api_gateway_rest_api.main.id
  resource_id             = aws_api_gateway_resource.todo.id
  http_method             = aws_api_gateway_method.delete_todo.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.todos.invoke_arn
}

resource "aws_lambda_permission" "api_gateway" {
    statement_id  = "AllowAPIGatewayInvoke"
    action        = "lambda:InvokeFunction"
    function_name = aws_lambda_function.todos.function_name
    principal     = "apigateway.amazonaws.com"
    source_arn    = "${aws_api_gateway_rest_api.main.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "main" {
    depends_on = [
        aws_api_gateway_integration.create_todo,
        aws_api_gateway_method.create_todo,
        aws_api_gateway_method.get_todos,
        aws_api_gateway_method.update_todo,
        aws_api_gateway_method.delete_todo
    ]
    rest_api_id = aws_api_gateway_rest_api.main.id
}

resource "aws_api_gateway_stage" "main" {
    deployment_id = aws_api_gateway_deployment.main.id
    rest_api_id   = aws_api_gateway_rest_api.main.id
    stage_name    = var.environment

    depends_on = [

    aws_api_gateway_integration.create_todo,
    aws_api_gateway_integration.get_todos,
    aws_api_gateway_integration.update_todo,
    aws_api_gateway_integration.delete_todo,
    aws_api_gateway_method.create_todo,
    aws_api_gateway_method.get_todos,
    aws_api_gateway_method.update_todo,
    aws_api_gateway_method.delete_todo
        
    ]

    tags = {
        Name        = "${var.project_name}-${var.environment}-api-stage"
        Environment = var.environment
        Project     = var.project_name
    }
}