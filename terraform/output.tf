output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.hostel_alb.dns_name
}

output "backend_target_group_arn" {
  description = "Backend Target Group ARN"
  value       = aws_lb_target_group.backend_tg.arn
}

output "frontend_target_group_arn" {
  description = "Frontend Target Group ARN"
  value       = aws_lb_target_group.frontend_tg.arn
}
