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
  description = "Local path of the pinned Ubuntu cloud image (qcow2), downloaded and checksum-verified by host.yml (vm_base_image_cache in ansible/group_vars/hetzner_host.yml)"
  type        = string
  default     = "/var/lib/vm-images/ubuntu-26.04-server-cloudimg-amd64-20261212.img"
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
