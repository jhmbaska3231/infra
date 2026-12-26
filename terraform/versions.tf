terraform {
  required_version = "~> 1.17" # 1.17 or newer within 1.x; the server pins the exact version (Ansible)

  # State locking: Hetzner ignores conditional writes on versioned buckets
  # (tested), so the S3 lock file cannot work here. Versioning is kept for
  # state rollback; concurrent runs are blocked by a flock wrapper on the
  # server instead (ansible/roles/hetzner_host/files/terraform-wrapper.sh).
  backend "s3" {
    bucket       = "tuition-terraform-state"
    key          = "infra/terraform.tfstate"
    region       = "nbg1"
    use_lockfile = false # see the comment above the backend block

    endpoints = {
      s3 = "https://nbg1.your-objectstorage.com"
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
      version = "~> 0.9.9" # 0.9 is a full rewrite that mirrors libvirt's XML; the 0.8 schema is gone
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
