resource "libvirt_network" "k8s" {
  name      = var.network_name
  mode      = "open"      # libvirt adds no firewall rules; Ansible's rules.v4 owns NAT + filtering
  bridge    = "virbr-k8s" # fixed name so the firewall can match it (max 15 chars); must match vm_bridge
  addresses = [var.network_cidr]
  autostart = true

  dhcp {
    enabled = true
  }

  dns {
    enabled    = true
    local_only = false
  }
}
