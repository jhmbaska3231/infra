# Base image: copied once from the pinned local file, shared read-only by all
# nodes. The name must match vm_base_image_pattern in
# ansible/group_vars/hetzner_host.yml (the AppArmor rule).
resource "libvirt_volume" "base" {
  name   = "ubuntu-26.04-cloudimg.qcow2"
  pool   = var.storage_pool
  source = var.base_image_source
  format = "qcow2"
}

# Per-node disk: copy-on-write overlay on the base image
resource "libvirt_volume" "node" {
  for_each = var.nodes

  name           = "${each.key}.qcow2"
  pool           = var.storage_pool
  base_volume_id = libvirt_volume.base.id
  size           = each.value.disk_gb * 1024 * 1024 * 1024
  format         = "qcow2"
}
