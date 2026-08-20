environment = "prod"
zone        = "ru-central1-a"

vm_name = "future20-prod-app"

cores         = 8
memory_gb     = 16
core_fraction = 100
preemptible   = false

boot_disk_size_gb  = 100
boot_disk_image_id = "fd8kdq6d0p8sc9cv3bfr" # ubuntu-22-04-lts

attach_disk_size_gb = 200

subnet_id        = "e3lxxxxxxxxxxxxxxxxx"
assign_public_ip = false

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... prod-key"
