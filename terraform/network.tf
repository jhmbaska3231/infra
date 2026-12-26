# The VM network. "open" mode: libvirt adds no firewall rules; Ansible's
# rules.v4 owns NAT and filtering. No DHCP: every VM gets a static address from
# cloud-init (cloud-init/network-config.yaml.tpl), so nothing here changes when
# nodes are added or replaced, and no address can collide with MetalLB's range.
# libvirt still runs dnsmasq on the gateway address for DNS.
#
# Provider 0.9.8+ replaces the whole network on any change except autostart,
# which briefly disconnects every VM: treat edits here as a rebuild.
resource "libvirt_network" "k8s" {
  name      = var.network_name
  autostart = true

  forward = {
    mode = "open"
  }

  # Fixed name so the firewall can match it (max 15 characters).
  bridge = {
    name = var.network_bridge
  }

  ips = [
    {
      address = local.network_gateway
      prefix  = local.network_prefix
    }
  ]

  dns = {
    enable = "yes"
  }
}
