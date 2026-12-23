# Terraform AWS Lab

A web server on AWS, built with Terraform.

Internet -> Internet Gateway -> VPC -> Public Subnet -> EC2 (Apache)

## What it uses
- Custom VPC, public subnet, internet gateway and route table
- Security group that only allows inbound HTTP (port 80)
- EC2 instance that installs Apache on first boot
- Remote state in S3 with versioning and locking
- GitHub Actions running fmt, init and validate on every push and pull request

## Run it
Change the bucket name in backend.tf to your own, then run:

    terraform init
    terraform plan
    terraform apply

## Clean up

    terraform destroy
