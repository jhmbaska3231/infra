terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "eduspark-terraform-state"
    key          = "infra/terraform.tfstate"
    region       = "hel1"
    use_lockfile = true

    endpoints = {
      s3 = "https://hel1.your-objectstorage.com"
    }

    # these are aws specific checks, not needed for hetzner s3
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
    use_path_style              = true
  }

  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.8.3" # legacy API; v0.9+ is a full rewrite with a different schema
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}
