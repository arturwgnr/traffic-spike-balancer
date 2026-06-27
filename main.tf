terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
}

#Subnets
resource "aws_subnet" "main_sub_1" {
  vpc_id = aws_vpc.main_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "eu-west-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "main_sub_2" {
  vpc_id = aws_vpc.main_vpc.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "eu-west-1b"
   map_public_ip_on_launch = true
}

#Internet Gateway
resource "aws_internet_gateway" "wizard_gatekeeper" {
  vpc_id = aws_vpc.main_vpc.id
}

#Route Table
resource "aws_route_table" "wizard_route" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.wizard_gatekeeper.id
  }
}

#Association
resource "aws_route_table_association" "wizard_pass_card_1" {
  subnet_id = aws_subnet.main_sub_1.id

  route_table_id = aws_route_table.wizard_route.id
}

resource "aws_route_table_association" "wizard_pass_card_2" {
  subnet_id = aws_subnet.main_sub_2.id

  route_table_id = aws_route_table.wizard_route.id
}

#Security Groups
resource "aws_security_group" "wizard_security" {
  name = "wizard-security"
  description = "Security Group Web" 
  vpc_id = aws_vpc.main_vpc.id
}

resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.wizard_security.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.wizard_security.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" 
}

#Load Balancer
resource "aws_lb" "wizard_balancer" {
  name = "wizard-balancer"
  internal = false
  load_balancer_type = "application" 
  security_groups = [aws_security_group.wizard_security.id]
  subnets = [aws_subnet.main_sub_1.id, aws_subnet.main_sub_2.id]
}

#LB - Target Group
resource "aws_lb_target_group" "wizard_school" {
  name = "wizard-school-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = aws_vpc.main_vpc.id
}

#LB - Listener
resource "aws_lb_listener" "redirect_magic" {
  load_balancer_arn = aws_lb.wizard_balancer.arn
  port = "80"
  protocol = "HTTP"
 
 default_action {
   type = "forward"
   target_group_arn = aws_lb_target_group.wizard_school.arn
 }

}

#Auto Scaling
resource "aws_launch_template" "magic_spell_template" {
  name = "mg-sp-template"
  image_id = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.wizard_security.id]
  user_data = filebase64("${path.module}/user_data.sh")
}

resource "aws_autoscaling_group" "wizard_society" {
  vpc_zone_identifier = [aws_subnet.main_sub_1.id, aws_subnet.main_sub_2.id]
  max_size         = 4
  min_size         = 2

  target_group_arns = [aws_lb_target_group.wizard_school.arn]

  launch_template {
    id = aws_launch_template.magic_spell_template.id
    version = "$Latest"
  }
}
#Scales
resource "aws_autoscaling_policy" "ragnarok_scale_out" {
  name                   = "ragnarok-scale-out"
  scaling_adjustment     = 1  # Adiciona 1 servidor
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.wizard_society.name
}

resource "aws_autoscaling_policy" "ragnarok_scale_in" {
  name                   = "ragnarok-scale-in"
  scaling_adjustment     = -1 # Remove 1 servidor (repare o sinal de menos)
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.wizard_society.name
}

#Cloud Watch
resource "aws_cloudwatch_metric_alarm" "high_cpu_messenger" {
  alarm_name = "the-messenger-in"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.wizard_society.name
  }

  alarm_description = "This metric monitors cpu utilization"
  alarm_actions = [aws_autoscaling_policy.ragnarok_scale_out.arn]

}
#Cloud Watch
resource "aws_cloudwatch_metric_alarm" "low_cpu_messenger" {
  alarm_name = "the-messenger-out"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 40

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.wizard_society.name
  }

  alarm_description = "This metric monitors cpu utilization"
  alarm_actions = [aws_autoscaling_policy.ragnarok_scale_in.arn]

}

# Cria o balde (Bucket) no S3 para o Frontend
resource "aws_s3_bucket" "cyber_front" {
  bucket = "wizard-cyberpunk-dashboard-2026" # Escolha um nome unico globalmente
}

# Configura o S3 para se comportar como um servidor web de arquivos estaticos
resource "aws_s3_bucket_website_configuration" "front_config" {
  bucket = aws_s3_bucket.cyber_front.id

  index_document {
    suffix = "index.html"
  }
}

# Faz o upload automatico do seu index.html para dentro do bucket
resource "aws_s3_object" "upload_front" {
  bucket       = aws_s3_bucket.cyber_front.id
  key          = "index.html"
  source       = "${path.module}/index.html"
  content_type = "text/html"
}

# Permissões públicas para o Bucket S3 do Frontend Cyberpunk
resource "aws_s3_bucket_public_access_block" "front_public_block" {
  bucket = aws_s3_bucket.cyber_front.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "allow_public_access" {
  bucket     = aws_s3_bucket.cyber_front.id
  depends_on = [aws_s3_bucket_public_access_block.front_public_block]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.cyber_front.arn}/*"
      }
    ]
  })
}

# ==========================================
# OUTPUTS - EXIBIÇÃO NO TERMINAL
# ==========================================
output "backend_load_balancer_url" {
  description = "URL do balanceador (Cole no JavaScript do seu index.html)"
  value       = "http://${aws_lb.wizard_balancer.dns_name}"
}

output "frontend_cyberpunk_url" {
  description = "A URL ONLINE do seu painel Cyberpunk para abrir no navegador"
  value       = "http://${aws_s3_bucket_website_configuration.front_config.website_endpoint}"
}
