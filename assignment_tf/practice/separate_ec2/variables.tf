variable "access_key" {}

variable "secret_key" {}

variable "region" {
    default = "eu-north-1"
    type = string
  
}
variable "az1" {
    default = "eu-north-1a"
    type = string
  
}
variable "az2" {
    default = "eu-north-1b"
    type = string
  
}
variable "ami" {
    default = "ami-0aba19e56f3eaec05"
    type = string
  
}
variable "instance_type" {
    default = "t3.micro"
    type = string
  
}
variable "key_name" {
    default = "new-key-pair"
  
}
