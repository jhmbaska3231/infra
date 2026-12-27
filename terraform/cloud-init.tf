# Fixed MAC per node, derived from the last octet of its IP, so the guest's
# network config can match its interface by MAC: .10 -> 52:54:00:00:64:0a.
# 52:54:00 is the prefix QEMU uses for virtual NICs.
locals {
  node_mac = {
    for name, node in var.nodes :
    name => format("52:54:00:00:64:%02x", tonumber(split(".", node.ip)[3]))
  }
  network_prefix  = tonumber(split("/", var.network_cidr)[1])
  network_gateway = cidrhost(var.network_cidr, 1)
}

# Builds the cloud-init ISO in a temporary folder on the server. It is only
# read once, when the volume below is created.
resource "libvirt_cloudinit_disk" "node" {
  for_each = var.nodes

  name = "${each.key}-cloudinit"

  user_data = templatefile("${path.module}/cloud-init/user-data.yaml.tpl", {
    hostname       = each.key
    vm_user        = var.vm_user
    ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
  })

  # A stable instance-id: cloud-init runs its first-boot steps once per
  # instance-id, so it must not change while the VM lives.
  meta_data = yamlencode({
    instance-id    = each.key
    local-hostname = each.key
  })

  network_config = templatefile("${path.module}/cloud-init/network-config.yaml.tpl", {
    mac     = local.node_mac[each.key]
    address = "${each.value.ip}/${local.network_prefix}"
    gateway = local.network_gateway
  })
}

# Uploads the ISO into the storage pool, where the VM reads it as a cdrom.
# The format must be "iso": libvirt detects ISO content, and "raw" makes the
# apply fail with an inconsistent result (provider issue #1378).
resource "libvirt_volume" "cloudinit" {
  for_each = var.nodes

  name = "${each.key}-cloudinit.iso"
  pool = var.storage_pool

  target = {
    format = {
      type = "iso"
    }
  }

  create = {
    content = {
      url = libvirt_cloudinit_disk.node[each.key].path
    }
  }

  # Cloud-init only reads this ISO at a VM's first boot, so a change to its
  # content must never touch a running VM. Without this, a new ISO path (after
  # /tmp is emptied, or after a user-data edit) replaces the volume and changes
  # the VM's cdrom. To give an existing VM new cloud-init data, replace the VM.
  lifecycle {
    ignore_changes = [create]
  }
}
