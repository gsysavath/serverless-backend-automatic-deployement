resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier     = "aurora-cluster"
  engine                 = "aurora-mysql"
  engine_version         = "8.0.mysql_aurora.3.10.0"
  master_username        = var.rds_admin_creds.username
  master_password        = var.rds_admin_creds.password
  db_subnet_group_name   = aws_db_subnet_group.secure_subnet_group.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  storage_encrypted      = true
  skip_final_snapshot    = true
  apply_immediately      = true

  serverlessv2_scaling_configuration {
    min_capacity = 0
    max_capacity = 4
  }

  depends_on = [aws_lambda_function.mysql_setup, aws_cloudwatch_event_target.rds_event_lambda_target]
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier          = "aurora-instance"
  cluster_identifier  = aws_rds_cluster.aurora_cluster.id
  engine              = aws_rds_cluster.aurora_cluster.engine
  engine_version      = aws_rds_cluster.aurora_cluster.engine_version
  instance_class      = "db.serverless"
  publicly_accessible = false
}

#Lambda for intial setup

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "assume_lambda_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "iam_for_lambda" {
  name               = "iam-for-lambda"
  assume_role_policy = data.aws_iam_policy_document.assume_lambda_role.json
}

resource "aws_iam_policy" "ssm_read_policy" {
  name        = "lambda-ssm-read-policy"
  description = "Allows lambda expressions to read SSM params"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:ssm:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:parameter/*"
      },
      {
        Action   = "kms:Decrypt",
        Effect   = "Allow",
        Resource = "arn:aws:kms:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:alias/aws/ssm"
      },
      {
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Action = [
          "ec2:CreateNetworkInterface",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DeleteNetworkInterface"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "aws_iam_role_policy_attachment" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = aws_iam_policy.ssm_read_policy.arn
}

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
#Build the binary for lambda from go code 
resource "null_resource" "init_function_binary" {
  triggers = {
    source_hash = filesha256("${path.module}/lambda_code/mySQL_config_code/config_lambda.go")
  }
  provisioner "local-exec" {
    command = "cd ${path.module}/lambda_code/mySQL_config_code && GOOS=linux GOARCH=amd64 CGO_ENABLED=0 GOFLAGS=-trimpath go build -mod=readonly -ldflags='-s -w' -o bootstrap ."
  }
}

data "archive_file" "init_function_archive" {
  depends_on = [null_resource.init_function_binary]

  type        = "zip"
  source_file = "${path.module}/lambda_code/mySQL_config_code/bootstrap"
  output_path = "${path.module}/lambda_code/mySQL_config_code/mySQL_config_code.zip"
}


resource "aws_lambda_function" "mysql_setup" {
  function_name = "mysql-setup"
  handler       = "bootstrap"
  runtime       = "provided.al2023"
  role          = aws_iam_role.iam_for_lambda.arn
  memory_size   = 128

  vpc_config {
    subnet_ids         = [aws_subnet.secure_subnet.id]
    security_group_ids = [aws_security_group.init_function_sg.id]
  }

  filename         = "${path.module}/lambda_code/mySQL_config_code/mySQL_config_code.zip"
  source_code_hash = data.archive_file.init_function_archive.output_base64sha256
  timeout          = 20

  depends_on = [aws_vpc_endpoint.ssm_parameter_store_endpoint]
}


#Cloudwatch group to monitor lambda
resource "aws_cloudwatch_log_group" "log_group" {
  name              = "/aws/lambda/${aws_lambda_function.mysql_setup.function_name}"
  retention_in_days = 3

  lifecycle {
    prevent_destroy = false
  }
}
