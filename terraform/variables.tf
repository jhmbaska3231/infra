variable "network_name" {
  description = "Name of the libvirt NAT network"
  type        = string
  default     = "k8s-production-network"
}

variable "network_cidr" {
  description = "Subnet for the VM network"
  type        = string
  default     = "192.168.100.0/24"
}

variable "storage_pool" {
  description = "libvirt storage pool for volumes"
  type        = string
  default     = "default"
}

variable "base_image_source" {
  description = "URL or local path of the Ubuntu cloud image (qcow2)"
  type        = string
  default     = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "vm_user" {
  description = "Admin user created on each VM via cloud-init"
  type        = string
  default     = "k8suser"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key injected into each VM"
  type        = string
  default     = "~/.ssh/id_ed25519_k8sadmin.pub"
}

variable "nodes" {
  description = "Kubernetes node definitions"
  type = map(object({
    vcpus   = number
    ram_mb  = number
    disk_gb = number
    ip      = string
  }))
}
