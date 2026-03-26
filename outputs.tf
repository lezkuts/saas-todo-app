output "api_gateway_id" {
    value = "${aws_api_gateway_stage.main.invoke_url}/todos"
    description = "Base URL for the API"
}

output "cognito_user_pool_id" {
    value = aws_cognito_user_pool.main.id
    description = "ID of the Cognito User Pool"
}

output "cognito_user_pool_client_id" {
    value = aws_cognito_user_pool_client.app_client.id
    description = "ID of the Cognito User Pool Client"
}

output "dynamodb_table_name" {
    value = aws_dynamodb_table.todos.name
    description = "Name of the DynamoDB table for todos"
}