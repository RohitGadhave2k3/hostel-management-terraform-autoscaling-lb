provider "aws" {
  region = "us-east-1"
}

# Security group
resource "aws_security_group" "hostel_sg" {
  name        = "hostel-sg-tf"
  description = "Allow frontend/backend traffic"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = var.frontend_port
    to_port     = var.frontend_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = var.backend_port
    to_port     = var.backend_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Application Load Balancer
resource "aws_lb" "hostel_alb" {
  name               = "hostel-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.hostel_sg.id]
  subnets            = var.subnet_ids
}

# Frontend target group
resource "aws_lb_target_group" "frontend_tg" {
  name     = "frontend-tg"
  port     = var.frontend_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# Backend target group
resource "aws_lb_target_group" "backend_tg" {
  name     = "backend-tg"
  port     = var.backend_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

# ALB listener
resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.hostel_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend_tg.arn
  }
}

# ALB listener rule for backend
resource "aws_lb_listener_rule" "backend_rule" {
  listener_arn = aws_lb_listener.alb_listener.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend_tg.arn
  }

  condition {
    path_pattern {
      values = ["/api/*"]
    }
  }
}


# Launch Template
resource "aws_launch_template" "hostel_lt" {
  name_prefix   = "hostel-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name
  security_group_names = [aws_security_group.hostel_sg.id]

user_data = (<<EOF
#!/bin/bash
yum update -y
amazon-linux-extras install docker -y
service docker start
usermod -a -G docker ec2-user
curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

cd /home/ec2-user
if [ ! -d "hostel-management" ]; then
  git clone https://github.com/RohitGadhave2k3/hostel-management.git
fi
cd hostel-management

docker build -t hostel-management-backend ./backend
docker build -t hostel-management-frontend ./frontend
docker-compose up -d
EOF
)
}

# Auto Scaling Group
resource "aws_autoscaling_group" "hostel_asg" {
  desired_capacity     = var.asg_desired_capacity
  max_size             = var.asg_max_size
  min_size             = var.asg_min_size
  vpc_zone_identifier  = var.subnet_ids
  launch_template {
    id      = aws_launch_template.hostel_lt.id
    version = "$Latest"
  }

  target_group_arns = [
    aws_lb_target_group.frontend_tg.arn,
    aws_lb_target_group.backend_tg.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 60
}
