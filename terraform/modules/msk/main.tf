# MSK Cluster
resource "aws_msk_cluster" "main" {
  cluster_name           = "${var.name}-msk"
  kafka_version          = var.kafka_version
  number_of_broker_nodes = var.number_of_broker_nodes

  broker_node_group_info {
    instance_type   = var.instance_type
    ebs_volume_size = var.ebs_volume_size
    client_subnets  = var.subnet_ids
    security_groups = [aws_security_group.msk.id]
  }

  dynamic "encryption_info" {
    for_each = var.kms_key_id != null ? [1] : []
    content {
      encryption_at_rest_kms_key_id = var.kms_key_id
    }
  }

  client_authentication {
    sasl {
      iam = var.enable_iam_auth
    }
  }

  tags = var.tags
}

# MSK Configuration
resource "aws_msk_configuration" "main" {
  kafka_versions = [var.kafka_version]
  name           = "${var.name}-msk-config"

  server_properties = var.server_properties

  tags = var.tags
}

# MSK Topics
resource "aws_msk_topic" "topics" {
  for_each = toset(var.topics)

  topic_name = each.value
  cluster_arn = aws_msk_cluster.main.arn
  partitions = var.topic_partitions
  replication_factor = var.topic_replication_factor

  depends_on = [aws_msk_cluster.main]
}
