terraform {
  backend "s3" {
    bucket = "project-bedrock-tfstate-dorcas"
    key    = "project-bedrock/terraform.tfstate"
    region = "us-east-1"
  }
}
