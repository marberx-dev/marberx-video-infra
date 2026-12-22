resource "aws_s3_bucket" "video" {
  bucket = var.bucket_name

  tags = {
    Name        = var.bucket_name
    Environment = "infra"
    Project     = "Marberx"
    Purpose     = "Images and Videos"
  }
}

# Allow public bucket policies for public object reads.
# ACLs stay blocked because ownership is BucketOwnerEnforced.
resource "aws_s3_bucket_public_access_block" "video" {
  bucket = aws_s3_bucket.video.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

# Disable ACLs
resource "aws_s3_bucket_ownership_controls" "video" {
  bucket = aws_s3_bucket.video.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Enable encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "video" {
  bucket = aws_s3_bucket.video.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_policy" "video" {
  bucket = aws_s3_bucket.video.id

  depends_on = [
    aws_s3_bucket_public_access_block.video
  ]

  policy = jsonencode(
    {
      "Version" : "2012-10-17",
      "Statement" : [
        {
          "Sid" : "AllowBackendUpload",
          "Effect" : "Allow",
          "Action" : [
            "s3:GetObject",
            "s3:PutObject"
          ],
          "Resource" : "arn:aws:s3:::marberx-video-infra/*"
        }
      ]
    }
  )
}

# Clean up incomplete multipart uploads
resource "aws_s3_bucket_lifecycle_configuration" "video" {
  bucket = aws_s3_bucket.video.id

  rule {
    id     = "cleanup-incomplete-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}