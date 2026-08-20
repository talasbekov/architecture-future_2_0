environment = "stage"
zone        = "ru-central1-b"

vm_name = "future20-stage-app"

cores         = 4
memory_gb     = 8
core_fraction = 50
preemptible   = false

boot_disk_size_gb  = 40
boot_disk_image_id = "fd8kdq6d0p8sc9cv3bfr" # ubuntu-22-04-lts

attach_disk_size_gb = 50

subnet_id        = "e9lxxxxxxxxxxxxxxxxx"
assign_public_ip = false

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI... stage-key"
