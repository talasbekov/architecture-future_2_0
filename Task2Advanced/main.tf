# Демонстрация того, что модуль из Task1Advanced переиспользуется поверх
# удалённого backend'а: тот же модуль vm, но состояние теперь лежит не
# локально, а в Object Storage (см. backend.tf) и разворачивается через CI/CD.
module "vm" {
  source = "../Task1Advanced/modules/vm"

  name        = var.vm_name
  environment = var.environment
  zone        = var.zone

  cores     = var.cores
  memory_gb = var.memory_gb

  boot_disk_size_gb  = var.boot_disk_size_gb
  boot_disk_image_id = var.boot_disk_image_id

  subnet_id      = var.subnet_id
  ssh_public_key = var.ssh_public_key

  labels = {
    project    = "future2.0"
    env        = var.environment
    managed_by = "ci-cd"
  }
}

output "instance_id" {
  value = module.vm.instance_id
}

output "internal_ip" {
  value = module.vm.internal_ip
}
