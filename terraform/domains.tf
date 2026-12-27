# The VMs ("domain" is libvirt's word for a VM). Disks are attached by file
# path, so libvirt's AppArmor helper can list them in each VM's own profile:
# its disk read-write, the base image (backing file) and its cloud-init ISO
# read-only, and nothing belonging to the other VMs.
resource "libvirt_domain" "node" {
  for_each = var.nodes

  name        = each.key
  type        = "kvm"
  memory      = each.value.ram_mb
  memory_unit = "MiB"
  vcpu        = each.value.vcpus
  autostart   = true
  running     = true

  # Exposes the host CPU's full feature set (no live migration to other CPUs).
  cpu = {
    mode = "host-passthrough"
  }

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
    boot_devices = [
      { dev = "hd" }
    ]
  }

  # terraform destroy shuts the guest down cleanly before deleting it.
  destroy = {
    graceful = true
    timeout  = 120
  }

  devices = {
    disks = [
      {
        device = "disk"
        driver = {
          name = "qemu"
          type = "qcow2"
        }
        source = {
          file = {
            file = libvirt_volume.node[each.key].path
          }
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
      },
      {
        # q35 has no IDE controller, so the cdrom goes on SATA.
        device    = "cdrom"
        read_only = true
        driver = {
          name = "qemu"
          type = "raw"
        }
        source = {
          file = {
            file = libvirt_volume.cloudinit[each.key].path
          }
        }
        target = {
          dev = "sda"
          bus = "sata"
        }
      }
    ]

    interfaces = [
      {
        mac = {
          address = local.node_mac[each.key]
        }
        model = {
          type = "virtio"
        }
        source = {
          network = {
            network = libvirt_network.k8s.name
          }
        }
      }
    ]

    # A serial port is required: Ubuntu cloud images boot with console=ttyS0
    # as the last console, and without a serial port the boot hangs in the
    # initramfs (Launchpad bug 1573095). The output goes to a log file on the
    # server instead of a pty, so every boot can be read afterwards:
    # sudo tail -f /var/log/libvirt/qemu/<vm>-serial.log
    serials = [
      {
        source = {
          file = {
            path   = "/var/log/libvirt/qemu/${each.key}-serial.log"
            append = "on"
          }
        }
        target = {
          type = "isa-serial"
          port = 0
        }
      }
    ]

    # Lets the qemu-guest-agent inside the VM (installed by cloud-init) talk to
    # libvirt: clean shutdowns, "virsh domifaddr --source agent".
    channels = [
      {
        source = {
          unix = {
            mode = "bind"
          }
        }
        target = {
          virt_io = {
            name = "org.qemu.guest_agent.0"
          }
        }
      }
    ]
  }
}
