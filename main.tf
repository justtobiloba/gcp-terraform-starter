#Make sure the compute engine is on
resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

#1 Network VPC with own subnet
resource "google_compute_network" "vpc" {
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.compute]
}
resource "google_compute_subnetwork" "subnet" {
  name          = "${var.name_prefix}-subnet"
  ip_cidr_range = "10.20.0.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}

#2 Firewall:allow SSH only from Google's IAP range, not from whole internet
resource "google_compute_firewall" "allow_ssh_iap" {
  name    = "${var.name_prefix}-allow-ssh-iap"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["ssh"]
}

#3 Service account the VM runs as (least priviledge)
resource "google_service_account" "vm_sa" {
  account_id   = "${var.name_prefix}-vm-sa"
  display_name = "LAB VM service account"
}

#4 Storage bucket (names must be totally unique)
resource "google_storage_bucket" "bucket" {
  name                        = "${var.project_id}-${var.name_prefix}-bucket"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true #Allows destroy delete it even with files inside
}

#5 IAM: the VM's service account can read the bucket, nothing more
resource "google_storage_bucket_iam_member" "vm_reads_bucket" {
  bucket = google_storage_bucket.bucket.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.vm_sa.email}"
}

#6. The VM itself: no public IP, so it isn't exposed to the internet
resource "google_compute_instance" "vm" {
  name         = "${var.name_prefix}-vm"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["ssh"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 10
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
  }

  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["cloud-platform"]
  }

  labels = {
    env     = "lab"
    owner   = "tobi"
    purpose = "terraform-practice"
  }
}

