# REST API 作成
resource "aws_api_gateway_rest_api" "todos" {
  name        = "${var.app_name}-api"
  description = "Serverless Todos REST API"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = {
    Name = "${var.app_name}-api"
  }
}

# /todos リソース
resource "aws_api_gateway_resource" "todos" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  parent_id   = aws_api_gateway_rest_api.todos.root_resource_id
  path_part   = "todos"
}

# /todos/{id} リソース
resource "aws_api_gateway_resource" "todo_by_id" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  parent_id   = aws_api_gateway_resource.todos.id
  path_part   = "{id}"
}
# ===== GET /todos =====
resource "aws_api_gateway_method" "get_todos" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todos.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_todos" {
  rest_api_id             = aws_api_gateway_rest_api.todos.id
  resource_id             = aws_api_gateway_resource.todos.id
  http_method             = aws_api_gateway_method.get_todos.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.todos["get_todos"].invoke_arn
}

# ===== POST /todos =====
resource "aws_api_gateway_method" "create_todo" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todos.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "create_todo" {
  rest_api_id             = aws_api_gateway_rest_api.todos.id
  resource_id             = aws_api_gateway_resource.todos.id
  http_method             = aws_api_gateway_method.create_todo.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.todos["create_todo"].invoke_arn
}

# ===== PUT /todos/{id} =====
resource "aws_api_gateway_method" "update_todo" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todo_by_id.id
  http_method   = "PUT"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.id" = true
  }
}

resource "aws_api_gateway_integration" "update_todo" {
  rest_api_id             = aws_api_gateway_rest_api.todos.id
  resource_id             = aws_api_gateway_resource.todo_by_id.id
  http_method             = aws_api_gateway_method.update_todo.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.todos["update_todo"].invoke_arn
}

# ===== DELETE /todos/{id} =====
resource "aws_api_gateway_method" "delete_todo" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todo_by_id.id
  http_method   = "DELETE"
  authorization = "NONE"

  request_parameters = {
    "method.request.path.id" = true
  }
}

resource "aws_api_gateway_integration" "delete_todo" {
  rest_api_id             = aws_api_gateway_rest_api.todos.id
  resource_id             = aws_api_gateway_resource.todo_by_id.id
  http_method             = aws_api_gateway_method.delete_todo.http_method
  type                    = "AWS_PROXY"
  integration_http_method = "POST"
  uri                     = aws_lambda_function.todos["delete_todo"].invoke_arn
}

# ===== CORS 設定（OPTIONS メソッド） =====
resource "aws_api_gateway_method" "options_todos" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todos.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options_todos" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todos.id
  http_method = aws_api_gateway_method.options_todos.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options_todos" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todos.id
  http_method = aws_api_gateway_method.options_todos.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "options_todos" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todos.id
  http_method = aws_api_gateway_method.options_todos.http_method
  status_code = aws_api_gateway_method_response.options_todos.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,DELETE,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }

  depends_on = [aws_api_gateway_integration.options_todos]
}

# ===== API Gateway デプロイ =====
resource "aws_api_gateway_deployment" "prod" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  stage_name  = "prod"

  depends_on = [
    aws_api_gateway_integration.get_todos,
    aws_api_gateway_integration.create_todo,
    aws_api_gateway_integration.update_todo,
    aws_api_gateway_integration.delete_todo,
    aws_api_gateway_integration.options_todos
  ]
}

# ===== Lambda に API Gateway の呼び出し許可 =====
resource "aws_lambda_permission" "api_gateway_invoke" {
  for_each = local.lambda_functions

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.todos[each.key].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.todos.execution_arn}/*/*"
}

# ===== 出力 =====
output "api_endpoint" {
  description = "API Gateway Endpoint URL"
  value       = "${aws_api_gateway_deployment.prod.invoke_url}/todos"
}

output "api_gateway_id" {
  description = "API Gateway ID"
  value       = aws_api_gateway_rest_api.todos.id
}

# ===== OPTIONS /todos/{id} (CORS) =====
resource "aws_api_gateway_method" "options_todo_by_id" {
  rest_api_id   = aws_api_gateway_rest_api.todos.id
  resource_id   = aws_api_gateway_resource.todo_by_id.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options_todo_by_id" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todo_by_id.id
  http_method = aws_api_gateway_method.options_todo_by_id.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options_todo_by_id" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todo_by_id.id
  http_method = aws_api_gateway_method.options_todo_by_id.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "options_todo_by_id" {
  rest_api_id = aws_api_gateway_rest_api.todos.id
  resource_id = aws_api_gateway_resource.todo_by_id.id
  http_method = aws_api_gateway_method.options_todo_by_id.http_method
  status_code = aws_api_gateway_method_response.options_todo_by_id.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,DELETE,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }

  depends_on = [aws_api_gateway_integration.options_todo_by_id]
}
