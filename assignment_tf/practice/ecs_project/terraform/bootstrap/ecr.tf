resource "aws_ecr_repository" "backend_ecr_repo" {
  name = "flask-backend-repo"
  force_delete = true
}

resource "aws_ecr_repository" "frontend_ecr_repo" {
  name = "express-frontend-repo"
  force_delete = true
}

