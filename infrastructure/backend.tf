terraform {
  backend "s3" {
    bucket       = "jiro-779-terraform-state-2026"
    key          = "retail-store/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}