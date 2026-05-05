resource "aws_dynamodb_table" "todos" {
  name         = var.app_name
  billing_mode = "PAY_PER_REQUEST" # 従量課金（無料枠で十分）
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S" # String
  }

  # ポイントインタイムリカバリ（自動バックアップ）
  point_in_time_recovery {
    enabled = true
  }

  # サーバー側暗号化
  server_side_encryption {
    enabled = true
  }

  # TTL 設定（オプション）
  ttl {
    attribute_name = "ttl"
    enabled        = false
  }

  tags = {
    Name = "${var.app_name}-table"
  }
}

# DynamoDB テーブルの ARN を出力
output "dynamodb_table_name" {
  description = "DynamoDB Table Name"
  value       = aws_dynamodb_table.todos.name
}

output "dynamodb_table_arn" {
  description = "DynamoDB Table ARN"
  value       = aws_dynamodb_table.todos.arn
}
