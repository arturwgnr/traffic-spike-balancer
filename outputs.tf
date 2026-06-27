

output "load_balancer_url" {
  description = "A URL publica do Application Load Balancer para acessar o app"
  value       = "http://${aws_lb.wizard_balancer.dns_name}"
}
