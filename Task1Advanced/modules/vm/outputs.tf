output "instance_id" {
  description = "ID созданной ВМ"
  value       = yandex_compute_instance.this.id
}

output "instance_name" {
  description = "Имя ВМ"
  value       = yandex_compute_instance.this.name
}

output "internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = yandex_compute_instance.this.network_interface[0].ip_address
}

output "external_ip" {
  description = "Внешний IP-адрес ВМ (пусто, если assign_public_ip = false)"
  value       = try(yandex_compute_instance.this.network_interface[0].nat_ip_address, null)
}

output "boot_disk_id" {
  description = "ID загрузочного диска"
  value       = yandex_compute_disk.boot.id
}

output "attached_disk_id" {
  description = "ID подключаемого диска (пусто, если не создавался)"
  value       = try(yandex_compute_disk.attached[0].id, null)
}

output "fqdn" {
  description = "FQDN ВМ внутри облачной сети"
  value       = yandex_compute_instance.this.fqdn
}
