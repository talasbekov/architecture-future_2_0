# Удалённое хранение состояния в S3-совместимом хранилище (Yandex Object Storage).
# Ключи доступа НЕ хранятся в коде — передаются через переменные окружения
# AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY (см. README и CI-пайплайн).
terraform {
  backend "s3" {
    bucket = "future20-terraform-state"
    key    = "envs/dev/terraform.tfstate" # переопределяется через -backend-config в CI для каждого окружения
    region = "ru-central1"

    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true

    # DynamoDB-совместимый лок недоступен у Yandex Object Storage,
    # поэтому блокировка состояния выключена — конкурентные apply
    # исключаются на уровне CI (concurrency-группа в workflow).
  }
}
