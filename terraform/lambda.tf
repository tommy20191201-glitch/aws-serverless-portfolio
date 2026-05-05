locals {
  lambda_functions = {
    get_todos = {
      handler = "get_todos.lambda_handler"
      timeout = 10
    }
    create_todo = {
      handler = "create_todo.lambda_handler"
      timeout = 10
    }
    update_todo = {
      handler = "update_todo.lambda_handler"
      timeout = 10
    }
    delete_todo = {
      handler = "delete_todo.lambda_handler"
      timeout = 10
    }
  }
}

# Lambda 関数コードを ZIP 化
data "archive_file" "lambda_source" {
  type        = "zip"
  source_dir  = "${path.module}/../lambda"
  output_path = "${path.module}/lambda_function.zip"

  excludes = [
    "__pycache__",
    "*.pyc",
  ]
}

# Lambda 関数を作成（ループで全 4 個）
resource "aws_lambda_function" "todos" {
  for_each = local.lambda_functions

  filename      = data.archive_file.lambda_source.output_path
  function_name = "${var.app_name}-${each.key}"
  role          = aws_iam_role.lambda_execution_role.arn
  handler       = each.value.handler
  runtime       = "python3.11"
  timeout       = each.value.timeout
  memory_size   = 256

  source_code_hash = data.archive_file.lambda_source.output_base64sha256

  environment {
    variables = {
      DYNAMODB_TABLE = aws_dynamodb_table.todos.name
      ENVIRONMENT    = var.environment
      LOG_LEVEL      = "INFO"
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_dynamodb_policy,
    aws_iam_role_policy.lambda_logs_policy
  ]

  tags = {
    Name = "${var.app_name}-${each.key}"
  }
}

# CloudWatch Logs グループ
resource "aws_cloudwatch_log_group" "lambda_logs" {
  for_each = local.lambda_functions

  name              = "/aws/lambda/${var.app_name}-${each.key}"
  retention_in_days = 14

  tags = {
    Name = "${var.app_name}-${each.key}-logs"
  }
}

# Lambda 関数の ARN を出力
output "lambda_function_arns" {
  description = "Lambda Function ARNs"
  value = {
    for k, v in aws_lambda_function.todos : k => v.arn
  }
}
