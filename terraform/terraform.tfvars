nodes = {
  k8s-master = {
    vcpus   = 2
    ram_mb  = 6144
    disk_gb = 40
    ip      = "192.168.100.10"
  }
  k8s-worker-1 = {
    vcpus   = 2
    ram_mb  = 12288
    disk_gb = 60
    ip      = "192.168.100.11"
  }
  k8s-worker-2 = {
    vcpus   = 2
    ram_mb  = 12288
    disk_gb = 60
    ip      = "192.168.100.12"
  }
  k8s-worker-3 = {
    vcpus   = 2
    ram_mb  = 12288
    disk_gb = 60
    ip      = "192.168.100.13"
  }
}
