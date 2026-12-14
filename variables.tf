variable "project_id" {
  description = "My GCP project ID"
  type        = string
}

variable "region" {
  description = "Region for resources"
  type        = string
  default     = "europe-west2"
}

variable "zone" {
  description = "Zone for the VM"
  type        = string
  default     = "europe-west2-a"
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "tobi-lab"
}

variable "machine_type" {
  description = "VM size"
  type        = string
  default     = "e2-micro"
}
