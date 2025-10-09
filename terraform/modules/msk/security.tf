# Security Group for MSK
resource "aws_security_group" "msk" {
  name_prefix = "${var.name}-msk-"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.allowed_security_group_ids
    content {
      description     = "Kafka from allowed security groups"
      from_port       = 9092
      to_port         = 9092
      protocol        = "tcp"
      security_groups = [ingress.value]
    }
  }

  dynamic "ingress" {
    for_each = var.enable_iam_auth ? var.allowed_security_group_ids : []
    content {
      description     = "Kafka SASL from allowed security groups"
      from_port       = 9096
      to_port         = 9096
      protocol        = "tcp"
      security_groups = [ingress.value]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.name}-msk-sg"
  })
}
