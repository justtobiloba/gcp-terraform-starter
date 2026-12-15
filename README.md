# GCP Terraform Starter

Provisions a secure Google cloud environment with terraform.

## What it builds
- Custom VPC  and subnet (europe-west2)
- Firewall rule allowing SSH only from Google's IAP range
- Compute Engine VM (e2-micro, Debian 12) with no public IP
- Cloud storage bucket with uniform bucket-level access
- Service account for the VM with read-only access to the bucket

## Design choices
- **No public IP**: The VM isn't exposed to the internet SSH goes through IAP
- **Least privilege**: The VM's service account can only read the bucket
- **Custom VPC**: own subnet and CIDR range instead of the default network.

## How to run
1. Create 'terraform.tfvars' with project_id = "your-project-id"
2.'gcloud auth application-default login'
3. 'terraform-init'
4. 'terraform-plan'
5. 'terraform-apply'
6. 'terraform-destroy' when finished

## Learning
## What I learned
- The plan/apply workflow, and the difference between in-place updates (~) and replacements (-/+)
- How resource references create dependencies automatically
- Why state files are kept out of Git
- Some errors only appear at apply time (e.g. an invalid IAM role name passed validate but was rejected by Google)
