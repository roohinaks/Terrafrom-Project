data "terraform_remote_state" "bootstrap" {
  backend = "s3"

  config = {
    bucket = "my-state-bucket-rks-v1"
    key = "bootstrap/terraform.tfstate"
    region = "eu-north-1"
  }
  
}

resource "aws_ecs_cluster" "cluster" {
  name = "app-cluster"
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "ecs_task_execution_role" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "backend" {
  family                   = "backend"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([{
    name  = "backend"
    # image = var.backend_image
    image = "${data.terraform_remote_state.bootstrap.outputs.backend_repo_url}:${var.image_tag}"
    portMappings = [{ containerPort = 8000 }]
  }])

}

resource "aws_ecs_task_definition" "frontend" {
  family                   = "frontend"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  


  container_definitions = jsonencode([{
    name  = "frontend"
    # image = var.frontend_image
    image = "${data.terraform_remote_state.bootstrap.outputs.frontend_repo_url}:${var.image_tag}"
    portMappings = [{ containerPort = 3000 }]
    environment = [
      {
        name = "BACKEND_URL"
        value = "http://${aws_lb.alb.dns_name}/api/submit"
      }
  ]
  }])
 
}

resource "aws_ecs_service" "frontend_service" {
  name = "frontend-service"
  cluster = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.frontend.arn
  desired_count = 1
  launch_type = "FARGATE"

  network_configuration {
    subnets = [
      aws_subnet.public_subnet_1.id,
      aws_subnet.public_subnet_2.id
    ]

    security_groups = [aws_security_group.ecs_sg.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.alb_tg_frontend.arn
    container_name = "frontend"
    container_port = 3000
  }

  depends_on = [ aws_lb_listener.listener ]

}

resource "aws_ecs_service" "backend_service" {
  name = "backend-service"
  cluster = aws_ecs_cluster.cluster.id
  task_definition = aws_ecs_task_definition.backend.arn
  desired_count = 1
  launch_type = "FARGATE"

  network_configuration {
    subnets = [
      aws_subnet.public_subnet_1.id,
      aws_subnet.public_subnet_2.id
    ]

    security_groups = [ aws_security_group.ecs_sg.id ]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.alb_tg_backend.arn
    container_name = "backend"
    container_port = 8000
  }

  depends_on = [ aws_lb_listener.listener ]
  
}


