resource "yandex_compute_disk" "boot" {
  name     = "${var.name}-boot"
  zone     = var.zone
  size     = var.boot_disk_size_gb
  type     = var.boot_disk_type
  image_id = var.boot_disk_image_id

  labels = merge(var.labels, {
    environment = var.environment
  })
}

resource "yandex_compute_disk" "attached" {
  count = var.attach_disk_size_gb != null && var.attach_disk_size_gb > 0 ? 1 : 0

  name = "${var.name}-data"
  zone = var.zone
  size = var.attach_disk_size_gb
  type = var.attach_disk_type

  labels = merge(var.labels, {
    environment = var.environment
  })
}

resource "yandex_compute_instance" "this" {
  name        = var.name
  zone        = var.zone
  platform_id = var.platform_id

  resources {
    cores         = var.cores
    memory        = var.memory_gb
    core_fraction = var.core_fraction
  }

  scheduling_policy {
    preemptible = var.preemptible
  }

  boot_disk {
    disk_id = yandex_compute_disk.boot.id
  }

  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.attached
    content {
      disk_id = secondary_disk.value.id
    }
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = var.assign_public_ip
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }

  labels = merge(var.labels, {
    environment = var.environment
  })
}
