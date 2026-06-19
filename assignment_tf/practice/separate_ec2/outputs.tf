output "public_ip_frontend" {
    value = aws_instance.express_server.public_ip
}

output "public_ip_backend" {
    value = aws_instance.flask_server.public_ip
  
}