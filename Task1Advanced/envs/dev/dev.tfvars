environment = "dev"
zone        = "ru-central1-a"

vm_name = "future20-dev-app"

cores         = 2
memory_gb     = 4
core_fraction = 20
preemptible   = true

boot_disk_size_gb  = 20
boot_disk_image_id = "fd8kdq6d0p8sc9cv3bfr" # ubuntu-22-04-lts

attach_disk_size_gb = null

subnet_id        = "e2lxxxxxxxxxxxxxxxxx"
assign_public_ip = true

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... dev-key"
