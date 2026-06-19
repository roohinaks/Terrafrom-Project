variable "access_key" {}

variable "secret_key" {}
variable "region" {
    default = "eu-north-1"
    type = string
}
variable "ami" {
    default = "ami-0aba19e56f3eaec05"
    type = string
  
}
