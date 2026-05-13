provider "aws" {
  region = "eu-central-1"
}

# --- 1. S3 BUCKETLAR ---
resource "aws_s3_bucket" "raw_images" {
  bucket = "proje-raw-images-fsmadeit"
}

resource "aws_s3_bucket" "optimized_images" {
  bucket = "proje-optimized-images-fsmadeit"
}

# --- 2. LAMBDA HAZIRLIK (ZIP) ---
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py" 
  output_path = "lambda_function_payload.zip"
}

# --- 3. IAM ROLE VE POLİTİKALAR ---
resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda_fsm"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

# Log İzni (Managed Policy)
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_policy" "lambda_s3_policy" {
  name = "lambda_s3_policy_fsm"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject"]
        Effect   = "Allow"
        # Hem bucket'ın kendisi hem de içindeki dosyalar (/*)
        Resource = [
          "${aws_s3_bucket.raw_images.arn}",
          "${aws_s3_bucket.raw_images.arn}/*"
        ]
      },
      {
        Action   = ["s3:PutObject"]
        Effect   = "Allow"
        # Hem hedef bucket hem de içindeki dosyalar (/*)
        Resource = [
          "${aws_s3_bucket.optimized_images.arn}",
          "${aws_s3_bucket.optimized_images.arn}/*"
        ]
      }
    ]
  })
}
resource "aws_iam_role_policy_attachment" "lambda_s3_attach" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = aws_iam_policy.lambda_s3_policy.arn
}

resource "aws_lambda_function" "image_processor" {
  timeout     = 30   # 3 saniyeden 30 saniyeye çıkardık (Görsel işleme için şart)
  memory_size = 512  # 128 MB çok az, Pillow için 512 MB yapalım (Daha hızlı çalışır)
  filename      = "lambda_function_payload.zip"
  function_name = "image_processor"
  role          = aws_iam_role.iam_for_lambda.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.9"

  # Katmanı buraya ekliyoruz, ayrı bir 'resource' bloğuna gerek yok
  layers = ["arn:aws:lambda:eu-central-1:770693421928:layer:Klayers-p39-pillow:1"]

  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

# --- 5. İZİNLER VE TETİKLEYİCİ ---
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3Bucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.image_processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.raw_images.arn
}

resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = aws_s3_bucket.raw_images.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.image_processor.arn
    events              = ["s3:ObjectCreated:*"]
  }
  depends_on = [aws_lambda_permission.allow_s3]
}
