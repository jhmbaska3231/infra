resource "libvirt_domain" "node" {
  for_each = var.nodes

  name      = each.key
  memory    = each.value.ram_mb
  vcpu      = each.value.vcpus
  autostart = true

  cloudinit = libvirt_cloudinit_disk.node[each.key].id

  cpu {
    mode = "host-passthrough"
  }

  network_interface {
    network_id     = libvirt_network.k8s.id
    hostname       = each.key
    addresses      = [each.value.ip]
    wait_for_lease = true
  }

  disk {
    volume_id = libvirt_volume.node[each.key].id
  }

  console {
    type        = "pty"
    target_port = "0"
    target_type = "serial"
  }

  graphics {
    type        = "vnc"
    listen_type = "address"
  }
}
