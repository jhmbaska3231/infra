#cloud-config
hostname: ${hostname}
manage_etc_hosts: true

users:
  - name: ${vm_user}
    groups: [sudo]
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: true
    ssh_authorized_keys:
      - ${ssh_public_key}

ssh_pwauth: false

package_update: true
packages:
  - qemu-guest-agent
  - chrony
  - unattended-upgrades
  - open-iscsi      # Longhorn: required on every node to attach volumes
  - nfs-common      # Longhorn: needed for RWX volumes; small and harmless otherwise

write_files:
  # Kernel modules loaded at every boot
  - path: /etc/modules-load.d/kubernetes.conf
    content: |
      overlay
      br_netfilter
      iscsi_tcp

  - path: /etc/sysctl.d/99-kubernetes.conf
    content: |
      net.bridge.bridge-nf-call-iptables  = 1
      net.bridge.bridge-nf-call-ip6tables = 1
      net.ipv4.ip_forward                 = 1
      vm.swappiness                       = 1

  # Ubuntu's default 50unattended-upgrades already limits automatic
  # installs to the -security pocket; this file only adds the schedule
  # and makes "never reboot automatically" explicit.
  - path: /etc/apt/apt.conf.d/52-unattended-policy
    content: |
      // Managed by cloud-init
      Unattended-Upgrade::Automatic-Reboot "false";
      APT::Periodic::Update-Package-Lists "1";
      APT::Periodic::Unattended-Upgrade "1";

runcmd:
  - modprobe overlay
  - modprobe br_netfilter
  - modprobe iscsi_tcp
  - sysctl --system
  - systemctl enable --now qemu-guest-agent chrony unattended-upgrades iscsid
  # multipathd claims Longhorn's block devices and breaks volume mounts;
  # these VMs have no multipath storage, so it is safe to turn off.
  - systemctl disable --now multipathd.service multipathd.socket || true
