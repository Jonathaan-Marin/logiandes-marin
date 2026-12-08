resource "aws_iam_role" "pgbackrest" {
  name = "logiandes-tarea3-pgbackrest"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "pgbackrest" {
  name = "pgbackrest-s3-access"
  role = aws_iam_role.pgbackrest.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = aws_s3_bucket.pgbackrest.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:AbortMultipartUpload",
          "s3:ListMultipartUploadParts"
        ]
        Resource = "${aws_s3_bucket.pgbackrest.arn}/*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "pgbackrest" {
  name = "logiandes-tarea3-pgbackrest"
  role = aws_iam_role.pgbackrest.name
}
