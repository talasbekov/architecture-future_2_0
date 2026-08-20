variable "zone" {
  description = "Зона доступности"
  type        = string
}

variable "environment" {
  description = "Название окружения"
  type        = string
}

variable "vm_name" {
  description = "Имя ВМ"
  type        = string
}

variable "cores" {
  type = number
}

variable "memory_gb" {
  type = number
}

variable "core_fraction" {
  type    = number
  default = 100
}

variable "boot_disk_size_gb" {
  type = number
}

variable "boot_disk_image_id" {
  type = string
}

variable "attach_disk_size_gb" {
  type    = number
  default = null
}

variable "subnet_id" {
  type = string
}

variable "assign_public_ip" {
  type    = bool
  default = false
}

variable "ssh_user" {
  type    = string
  default = "ubuntu"
}

variable "ssh_public_key" {
  type = string
}

variable "preemptible" {
  type    = bool
  default = false
}
