variable "vpc_id" {
  description = "VPC ID"
  type        = string
  default     = "vpc-0b96e964476d42e02"
}

variable "subnet_ids" {
  description = "List of subnet IDs in different AZs"
  type        = list(string)
  default     = [
    "subnet-03a8a078611756b75", # subnet AZ1
    "subnet-03bb955d661ea0f7a"  # subnet AZ2, replace with your second subnet
  ]
}

variable "ami_id" {
  description = "AMI ID for EC2"
  type        = string
  default     = "ami-08079b2c3e50585a0"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.medium"
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
  default     = "hostel-key"
}

variable "frontend_port" {
  description = "Frontend port exposed"
  type        = number
  default     = 3000
}

variable "backend_port" {
  description = "Backend port exposed"
  type        = number
  default     = 5000
}

variable "asg_desired_capacity" {
  description = "Desired capacity for Auto Scaling Group"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Max size for Auto Scaling Group"
  type        = number
  default     = 4
}

variable "asg_min_size" {
  description = "Min size for Auto Scaling Group"
  type        = number
  default     = 1
}
