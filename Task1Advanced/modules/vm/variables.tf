variable "name" {
  description = "Имя виртуальной машины (используется как основа для имени инстанса и диска)"
  type        = string
}

variable "environment" {
  description = "Название окружения (dev, stage, prod) — используется только для тегов/лейблов, не влияет на логику модуля"
  type        = string
}

variable "zone" {
  description = "Зона доступности, в которой создаётся ВМ"
  type        = string
}

variable "cores" {
  description = "Количество vCPU ядер"
  type        = number
}

variable "memory_gb" {
  description = "Объём RAM в гигабайтах"
  type        = number
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU (5, 20, 50, 100)"
  type        = number
  default     = 100
}

variable "boot_disk_size_gb" {
  description = "Размер загрузочного диска, ГБ"
  type        = number
}

variable "boot_disk_type" {
  description = "Тип загрузочного диска (network-hdd, network-ssd, network-ssd-nonreplicated)"
  type        = string
  default     = "network-ssd"
}

variable "boot_disk_image_id" {
  description = "ID образа для загрузочного диска"
  type        = string
}

variable "attach_disk_size_gb" {
  description = "Размер подключаемого (дополнительного) диска, ГБ. Если 0 или null — диск не создаётся"
  type        = number
  default     = null
}

variable "attach_disk_type" {
  description = "Тип подключаемого диска"
  type        = string
  default     = "network-ssd"
}

variable "subnet_id" {
  description = "ID подсети, к которой подключается ВМ"
  type        = string
}

variable "assign_public_ip" {
  description = "Назначать ли публичный IP-адрес сетевому интерфейсу"
  type        = bool
  default     = false
}

variable "ssh_user" {
  description = "Имя пользователя для SSH-доступа"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ, прокидывается в метаданные ВМ (ssh-keys)"
  type        = string
}

variable "labels" {
  description = "Дополнительные лейблы/теги ВМ"
  type        = map(string)
  default     = {}
}

variable "platform_id" {
  description = "Платформа (поколение процессора)"
  type        = string
  default     = "standard-v3"
}

variable "preemptible" {
  description = "Прерываемая (дешёвая) ВМ или нет"
  type        = bool
  default     = false
}
