#!/usr/bin/env bash
# Managed by Ansible (hetzner_host role) - do not edit by hand.
#
# Hetzner ignores conditional writes on versioned buckets, so Terraform's S3
# lock file cannot protect the state (tested). This wrapper is the state lock
# instead: only one Terraform command can run at a time on this host, which is
# the only machine holding the state bucket's credentials.
#
# /usr/local/bin comes before /usr/bin in PATH, so "terraform" runs this file.
set -euo pipefail

lock_file="${HOME}/.terraform-infra.lock"

# Open the lock file on descriptor 9 and lock it without waiting. Terraform
# inherits descriptor 9 through exec, so the lock is held until it exits.
exec 9>"${lock_file}"
if ! flock --nonblock 9; then
  echo "terraform: another Terraform command is already running on this host." >&2
  echo "terraform: wait for it to finish, or find it with: pgrep -a terraform" >&2
  exit 75
fi

# The libvirt provider builds cloud-init ISOs in the temporary folder, and /tmp
# is a tmpfs that a reboot empties. A missing ISO makes the next plan want to
# rebuild every cloud-init disk, so keep them in a folder that survives reboots.
export TMPDIR="${HOME}/.cache/terraform-tmp"
mkdir -p "${TMPDIR}"
chmod 700 "${TMPDIR}"

exec /usr/bin/terraform "$@"
