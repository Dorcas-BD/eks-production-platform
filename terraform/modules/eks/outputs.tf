output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "node_sg_id" {
  value = aws_security_group.nodes.id
}

output "cluster_ca" {
  value = aws_eks_cluster.main.certificate_authority[0].data
}
