terraform {
  backend "s3" {
    bucket       = "tf-lab-state-delirosdan24"
    key          = "tf-lab/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
