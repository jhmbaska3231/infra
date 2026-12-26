# infra

the bottom layer of a small production kubernetes platform on a hetzner dedicated server, this repo turns a fresh ubuntu server into a host that runs four kubernetes vms, then installs rke2 on them

everything that runs inside kubernetes (ingress, storage, database, backups, monitoring, the app) lives in the companion repo [k8s-platform](https://github.com/jhmbaska3231/k8s-platform)

## how the layers fit together

```
hetzner server (ubuntu, public ip)               <- ansible: host.yml (this repo)
  └── libvirt vm network 192.168.100.0/24        <- terraform (this repo)
        ├── k8s-master    192.168.100.10         <- ansible: site.yml installs rke2 (this repo)
        ├── k8s-worker-1  192.168.100.11
        ├── k8s-worker-2  192.168.100.12
        └── k8s-worker-3  192.168.100.13
              └── everything inside kubernetes   <- k8s-platform/bootstrap.sh
```

## what is in this repo

| path | what it does |
|---|---|
| `ansible/host.yml` and `ansible/roles/hetzner_host/` | prepares the server: libvirt, ssh hardening, the firewall and port forwarding (public 80/443 to the cluster's ingress ip), the pinned vm base image, and pinned admin tools (terraform, kubectl, helm, kubeseal, argocd) |
| `terraform/` | creates the vm network, the disks and the four vms with libvirt, and writes the ansible inventory (`ansible/inventory/hosts.yml`, not committed) |
| `ansible/site.yml`, `roles/rke2_server/`, `roles/rke2_agent/` | installs rke2 at a pinned version, and upgrades it safely later (server first, then one worker at a time) |
| `ansible/group_vars/` | every pinned version and checksum, in one place |
| `s3/` | the hetzner object storage bucket policies (one key per bucket) and the lifecycle rule for the pg_dump bucket |
| `.github/`, `.pre-commit-config.yaml` | ci (terraform fmt and validate, ansible-lint) and local checks (the same plus gitleaks) |

## the machines

| name | vcpu | ram | disk | role |
|---|---|---|---|---|
| hetzner server | host | host | host | runs the vms, the firewall, terraform, kubectl, helm, argocd. the only machine with ssh to the vms |
| k8s-master | 2 | 6 gb | 40 gb | rke2 server (control plane and etcd) |
| k8s-worker-1 to 3 | 2 each | 12 gb each | 80 gb each | rke2 agents: all workloads, longhorn storage |

## common commands

all of these run on the server, from `~/infra`

```bash
# prepare or re apply the host
cd ~/infra/ansible && ansible-playbook host.yml -K

# create or change the vms (terraform state lives in s3)
cd ~/infra/terraform && AWS_PROFILE=hetzner-tfstate terraform init
AWS_PROFILE=hetzner-tfstate terraform plan
AWS_PROFILE=hetzner-tfstate terraform apply

# install rke2, or upgrade it after changing rke2_version + its checksum
cd ~/infra/ansible && ansible-playbook site.yml
```

## pinned versions

| tool | version | set in |
|---|---|---|
| rke2 | v1.37.4+rke2r1 | `ansible/group_vars/all.yml` (with the installer's sha256) |
| terraform | 1.17.3 (apt, held) | `ansible/group_vars/hetzner_host.yml` |
| kubectl | 1.37.4 (apt, held) | same |
| helm | v4.3.3 (sha256 checked) | same |
| kubeseal | 0.41.2 (sha256 checked, matches the sealed-secrets chart) | same |
| argocd cli | v3.6.7 (sha256 checked, matches the argo cd server) | same |
| terraform libvirt provider | ~> 0.9.9 | `terraform/versions.tf` |
| vm image | ubuntu 26.04 cloud image, build release-20261212 (sha256 checked, downloaded once by `host.yml`) | `ansible/group_vars/hetzner_host.yml` and `terraform/variables.tf` |

to upgrade anything, change the version (and its checksum) in one commit, then run the matching playbook

## rules this repo follows

- **no secrets in git:** s3 keys live in `~/.aws` on the one machine that needs each key, gitleaks runs before every commit and in ci
- **terraform runs only on the server:** the state bucket's key exists only there, and a small wrapper (`/usr/local/bin/terraform`) allows one terraform command at a time, as hetzner's object storage cannot lock the state file itself
- **the firewall is one file:** libvirt runs its network in "open" mode and adds no rules, so `rules.v4.j2` is the single source of truth for nat and filtering
- **versions are pinned and checked:** apt packages are held, downloads are verified against a sha256, and the rke2 playbook refuses downgrades or skipped minor versions
- **vms are disposable:** they can be rebuilt from this repo in under an hour, so there is no off node etcd backup
