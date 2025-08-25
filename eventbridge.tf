resource "aws_cloudwatch_event_rule" "rds_cluster_online" {
  name        = "rds-cluster-online-rule"
  description = "triggers initial setup lambda as soon as RDS cluster goes online"
  event_pattern = jsonencode({
    "source" : ["aws.rds"],
    "detail-type" : ["RDS DB Instance Event"],
    "detail" : {
      "SourceIdentifier" : ["aurora-instance"], #string literal to prevent cycle
      "Message" : ["DB instance created"]
    }
  })
}

resource "aws_cloudwatch_event_target" "rds_event_lambda_target" {
  rule      = aws_cloudwatch_event_rule.rds_cluster_online.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.mysql_setup.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.mysql_setup.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.rds_cluster_online.arn
}
