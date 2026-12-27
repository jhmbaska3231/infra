# cloud-init network config (netplan v2), written into each VM at first boot.
# Static address from terraform.tfvars; the network has no DHCP.
version: 2
ethernets:
  primary:
    match:
      macaddress: "${mac}"
    addresses:
      - "${address}"
    routes:
      - to: default
        via: "${gateway}"
    nameservers:
      addresses:
        - "${gateway}"
