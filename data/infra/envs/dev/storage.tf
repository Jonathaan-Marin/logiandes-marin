data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "pgbackrest" {
  bucket = "logiandes-pgbackrest-us-east-2-${data.aws_caller_identity.current.account_id}"

  tags = {
    Project   = "LogiAndes"
    Task      = "Tarea3"
    ManagedBy = "OpenTofu"
  }
}

resource "aws_s3_bucket_public_access_block" "pgbackrest" {
  bucket = aws_s3_bucket.pgbackrest.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "pgbackrest" {
  bucket = aws_s3_bucket.pgbackrest.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "pgbackrest" {
  bucket = aws_s3_bucket.pgbackrest.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "pgbackrest_bucket" {
  description = "Bucket de respaldos PostgreSQL."
  value       = aws_s3_bucket.pgbackrest.id
}
