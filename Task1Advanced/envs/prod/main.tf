module "vm" {
  source = "../../modules/vm"

  name        = var.vm_name
  environment = var.environment
  zone        = var.zone

  cores         = var.cores
  memory_gb     = var.memory_gb
  core_fraction = var.core_fraction
  preemptible   = var.preemptible

  boot_disk_size_gb  = var.boot_disk_size_gb
  boot_disk_image_id = var.boot_disk_image_id

  attach_disk_size_gb = var.attach_disk_size_gb

  subnet_id        = var.subnet_id
  assign_public_ip = var.assign_public_ip

  ssh_user       = var.ssh_user
  ssh_public_key = var.ssh_public_key

  labels = {
    project = "future2.0"
    env     = var.environment
  }
}
