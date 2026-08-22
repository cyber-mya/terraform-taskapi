terraform {
  backend "s3" {
    bucket         = "taskapi-tfstate-mya"
    key            = "taskapi/terraform.tfstate"
    region         = "eu-west-1"
    dynamodb_table = "taskapi-tf-lock"
    encrypt        = true
  }
}
