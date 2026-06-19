variable "region" {
  default = "eu-north-1"

}

variable "cidr_block" {
  default = "10.0.0.0/16"
}

# variable "backend_image" {}
# variable "frontend_image" {}

variable "image_tag" {

  default = "v1"
  
}