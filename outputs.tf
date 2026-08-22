output "instance_public_ip" {
  description = "Public IP address of the taskapi EC2 instance"
  value       = aws_instance.taskapi_server.public_ip
}

output "instance_id" {
  description = "ID of the taskapi EC2 instance"
  value       = aws_instance.taskapi_server.id
}
