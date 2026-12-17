variable "function_name" { type = string }
variable "role_arn" { type = string }
variable "bucket_name" { type = string }
variable "bucket_arn" { type = string }
variable "api_base_url" { type = string }

data "archive_file" "order_processor" {
  type        = "zip"
  source_file = "${path.module}/order_processor.py"
  output_path = "${path.module}/order_processor.zip"
}

resource "aws_lambda_function" "this" {
  function_name    = var.function_name
  description      = "Processes JSON order files uploaded under the incoming/ S3 prefix."
  role             = var.role_arn
  runtime          = "python3.12"
  handler          = "order_processor.lambda_handler"
  filename         = data.archive_file.order_processor.output_path
  source_code_hash = data.archive_file.order_processor.output_base64sha256
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      API_BASE_URL = var.api_base_url
    }
  }

  tags = { Name = var.function_name }
}

resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.this.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = var.bucket_arn
}

resource "aws_s3_bucket_notification" "incoming_orders" {
  bucket = var.bucket_name

  lambda_function {
    lambda_function_arn = aws_lambda_function.this.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "incoming/"
    filter_suffix       = ".json"
  }

  depends_on = [aws_lambda_permission.allow_s3]
}

output "function_name" { value = aws_lambda_function.this.function_name }
output "function_arn" { value = aws_lambda_function.this.arn }
