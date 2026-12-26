output "node_ips" {
  description = "Name -> IP map of all cluster nodes"
  value       = { for name, node in var.nodes : name => node.ip }
}

output "master_ip" {
  description = "IP of k8s-master (null when the node map has no k8s-master, as in a test run)"
  value       = try(var.nodes["k8s-master"].ip, null)
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory/hosts.yml"
  file_permission = "0644"

  content = yamlencode({
    all = {
      vars = {
        ansible_user                 = var.vm_user
        ansible_ssh_private_key_file = "~/.ssh/id_ed25519_k8sadmin"
        ansible_python_interpreter   = "/usr/bin/python3"
      }
      children = {
        rke2_servers = {
          hosts = {
            for name, node in var.nodes :
            name => { ansible_host = node.ip }
            if name == "k8s-master"
          }
        }
        rke2_agents = {
          hosts = {
            for name, node in var.nodes :
            name => { ansible_host = node.ip }
            if name != "k8s-master"
          }
        }
        k8s_cluster = {
          children = {
            rke2_servers = {}
            rke2_agents  = {}
          }
        }
      }
    }
  })
}
