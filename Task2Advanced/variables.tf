variable "environment" {
  description = "Название окружения (dev, stage, prod)"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
}

variable "vm_name" {
  type = string
}

variable "cores" {
  type = number
}

variable "memory_gb" {
  type = number
}

variable "boot_disk_size_gb" {
  type = number
}

variable "boot_disk_image_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "ssh_public_key" {
  type = string
}
