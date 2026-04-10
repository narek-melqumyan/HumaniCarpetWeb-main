terraform {
  backend "s3" {
    bucket         = "my-terraform-state-narek" # Имя твоей корзины в AWS (нужно создать заранее)
    key            = "dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
  }
}

# 1. Security Group для Фронтенда (открыты 80, 443)
resource "aws_security_group" "frontend_sg" {
  name = "frontend-sg"
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. Security Group для Бэкенда (открыт только порт приложения, например 5000)
# Важно: разрешаем входящий трафик только из Security Group фронтенда!
resource "aws_security_group" "backend_sg" {
  name = "backend-sg"
  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend_sg.id]
  }
}

# 3. Инстанс для Фронтенда
resource "aws_instance" "frontend" {
  ami           = "ami-xxxxxx"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.frontend_sg.id]
  tags = { Name = "Frontend-Server" }
}

# 4. Инстанс для Бэкенда
resource "aws_instance" "backend" {
  ami           = "ami-xxxxxx"
  instance_type = "t2.micro"
  vpc_security_group_ids = [aws_security_group.backend_sg.id]
  tags = { Name = "Backend-Server" }
}