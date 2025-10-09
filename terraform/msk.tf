# MSK Cluster
resource "aws_msk_cluster" "main" {
  cluster_name           = "${local.name}-msk"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type   = var.msk_instance_type
    ebs_volume_size = var.msk_storage_size
    client_subnets  = aws_subnet.private[*].id
    security_groups = [aws_security_group.msk.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_id = aws_kms_key.msk.arn
  }

  client_authentication {
    sasl {
      iam = true
    }
  }

  tags = local.common_tags
}

# KMS Key for MSK encryption
resource "aws_kms_key" "msk" {
  description             = "KMS key for MSK cluster encryption"
  deletion_window_in_days = 7

  tags = local.common_tags
}

# KMS Key Alias
resource "aws_kms_alias" "msk" {
  name          = "alias/${local.name}-msk"
  target_key_id = aws_kms_key.msk.key_id
}

# MSK Configuration
resource "aws_msk_configuration" "main" {
  kafka_versions = ["2.8.1"]
  name           = "${local.name}-msk-config"

  server_properties = <<PROPERTIES
auto.create.topics.enable=true
default.replication.factor=3
min.insync.replicas=2
num.partitions=3
PROPERTIES

  tags = local.common_tags
}

# MSK Topic (events)
resource "aws_msk_topic" "events" {
  topic_name = "events"
  cluster_arn = aws_msk_cluster.main.arn
  partitions = 3
  replication_factor = 3

  depends_on = [aws_msk_cluster.main]
}
