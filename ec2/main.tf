resource "aws_instance" "instance" {
  ami = var.ami
  instance_type = var.instance_type
  count = 1

    tags = {
        Name = "Helloworld"
    }
}
variable "ami" {
    description = "The AMI ID for the EC2 instance"
    type        = string
    default     = "ami-0b6c6ebed2801a5cb"
  
}

variable "instance_type" {
    description = "The type of instance to use"
    type        = string
    default     = "t3.micro"
}