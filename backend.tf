terraform {
  backend "s3" {
    bucket       = "marberx-terraform-state"
    key          = "marberx-video-app/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}
