resource "aws_dynamodb_table" "todos" {
    name = "${var.project_name}-${var.environment}-todos"
    billing_mode = "PAY_PER_REQUEST"

    hash_key = "tenant_id"
    range_key = "todo_id"

    attribute {
        name = "tenant_id"
        type = "S"
    }

    attribute {
        name = "todo_id"
        type = "S"
    }

    tags ={
        Name        = "${var.project_name}-${var.environment}-todos-table"
        Environment = var.environment
        Project     = var.project_name
    }
}