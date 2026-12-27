# Base image: uploaded once from the pinned local file (downloaded and
# checksum-verified by host.yml), shared read-only by all nodes through their
# backing_store. Capacity comes from the file's size.
resource "libvirt_volume" "base" {
  name = var.base_volume_name
  pool = var.storage_pool

  target = {
    format = {
      type = "qcow2"
    }
  }

  create = {
    content = {
      url = var.base_image_source
    }
  }
}

# Per-node disk: copy-on-write overlay on the base image (stores only its own
# changes). The guest grows its root filesystem to the full size on first boot.
resource "libvirt_volume" "node" {
  for_each = var.nodes

  name     = "${each.key}.qcow2"
  pool     = var.storage_pool
  capacity = each.value.disk_gb * 1024 * 1024 * 1024

  target = {
    format = {
      type = "qcow2"
    }
  }

  backing_store = {
    path = libvirt_volume.base.path
    format = {
      type = "qcow2"
    }
  }
}
