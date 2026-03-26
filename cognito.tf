resource "aws_cognito_user_pool" "main" {
    name = var.cognito_pool_name

     lifecycle {
    ignore_changes = [schema]   # ← add this block
     }

    password_policy {
      minimum_length = 8
      require_uppercase = true
      require_lowercase = true
      require_numbers = true
      require_symbols = false
    }

    schema {
        name = "tenant_id"
        attribute_data_type = "String"
        mutable = true
    }

    auto_verified_attributes = ["email"]

    tags = {
        Name        = "${var.project_name}-${var.environment}-cognito-user-pool"
        Environment = var.environment
        Project     = var.project_name
    }
}

resource "aws_cognito_user_pool_client" "app_client" {
    name = "${var.project_name}-app-client"
    user_pool_id = aws_cognito_user_pool.main.id


    explicit_auth_flows = ["ALLOW_USER_PASSWORD_AUTH",
     "ALLOW_REFRESH_TOKEN_AUTH"]
    generate_secret = false
}