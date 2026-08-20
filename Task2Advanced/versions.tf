terraform {
  # >= 1.6: в backend "s3" используются endpoints{}, use_path_style и
  # skip_s3_checksum — в более ранних версиях этих аргументов нет
  required_version = ">= 1.6.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.100.0"
    }
  }
}

provider "yandex" {
  zone = var.zone
}
