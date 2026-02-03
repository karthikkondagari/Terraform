
variable "topic_name" {
  default = "alerts-topic"
}

variable "email_subscriber" {
  default = "biryani401@gmail.com"
}

variable "sms_subscriber" {
  default = "+919876543210"
}


resource "aws_kms_key" "sns_kms" {
  description             = "KMS key for SNS encryption"
  deletion_window_in_days = 10
}

resource "aws_sns_topic" "alerts" {
  name              = var.topic_name
  kms_master_key_id = aws_kms_key.sns_kms.arn

  tags = {
    Environment = "prod"
    Project     = "alerts"
  }
}


data "aws_iam_policy_document" "sns_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "SNS:Publish",
      "SNS:Subscribe"
    ]

    resources = [aws_sns_topic.alerts.arn]
  }
}

resource "aws_sns_topic_policy" "default" {
  arn    = aws_sns_topic.alerts.arn
  policy = data.aws_iam_policy_document.sns_policy.json
}


resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.email_subscriber
}

resource "aws_sns_topic_subscription" "sms" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "sms"
  endpoint  = var.sms_subscriber
}

output "sns_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
