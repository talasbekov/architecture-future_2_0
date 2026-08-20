# Task 1. Модульная инфраструктура для нескольких сред

Универсальный Terraform-модуль `vm` для создания виртуальной машины в Yandex
Cloud и три готовых окружения (`dev`, `stage`, `prod`), которые переиспользуют
один и тот же модуль с разными наборами параметров через `.tfvars`.

## Структура

```
Task1Advanced/
├── modules/
│   └── vm/
│       ├── main.tf        # yandex_compute_instance + диски
│       ├── variables.tf   # входные параметры модуля
│       ├── outputs.tf     # id/ip/fqdn/диски
│       └── versions.tf    # требования к провайдеру
└── envs/
    ├── dev/
    │   ├── main.tf         # вызов модуля vm
    │   ├── variables.tf
    │   ├── outputs.tf
    │   ├── versions.tf
    │   └── dev.tfvars
    ├── stage/  (аналогично dev, + stage.tfvars)
    └── prod/   (аналогично dev, + prod.tfvars)
```

Внутри `modules/vm` нет ни одного захардкоженного значения окружения —
имя, размер ресурсов, диски, сеть и SSH-ключ передаются только через
переменные.

## Модуль `vm`

| Параметр | Тип | Обязательный | Описание |
|---|---|---|---|
| `name` | string | да | Имя ВМ |
| `environment` | string | да | dev/stage/prod — идёт только в лейблы |
| `zone` | string | да | Зона доступности |
| `cores` | number | да | Количество vCPU |
| `memory_gb` | number | да | Объём RAM, ГБ |
| `core_fraction` | number | нет (100) | Гарантированная доля vCPU |
| `boot_disk_size_gb` | number | да | Размер загрузочного диска |
| `boot_disk_type` | string | нет (network-ssd) | Тип загрузочного диска |
| `boot_disk_image_id` | string | да | Образ ОС |
| `attach_disk_size_gb` | number | нет | Доп. диск; `null` — не создаётся |
| `attach_disk_type` | string | нет (network-ssd) | Тип доп. диска |
| `subnet_id` | string | да | Подсеть |
| `assign_public_ip` | bool | нет (false) | Публичный IP |
| `ssh_user` / `ssh_public_key` | string | да | SSH-доступ |
| `labels` | map(string) | нет | Дополнительные лейблы |
| `platform_id` | string | нет (standard-v3) | Поколение платформы |
| `preemptible` | bool | нет (false) | Прерываемая ВМ |

### Outputs

`instance_id`, `instance_name`, `internal_ip`, `external_ip`, `boot_disk_id`,
`attached_disk_id`, `fqdn`.

## Окружения

| Окружение | cores/RAM | core_fraction | Диск | Доп. диск | Публичный IP | preemptible |
|---|---|---|---|---|---|---|
| dev | 2 / 4GB | 20% | 20GB | — | да | да |
| stage | 4 / 8GB | 50% | 40GB | 50GB | нет | нет |
| prod | 8 / 16GB | 100% | 100GB | 200GB | нет | нет |

Логика такая: dev — минимальные, прерываемые ресурсы с публичным IP для
быстрого доступа разработчиков; stage приближен к prod, но без публичного
доступа; prod — полноценные ресурсы, без прерываемости, с отдельным диском
под данные.

## Как запустить

```bash
cd envs/dev    # или envs/stage, envs/prod
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

Для stage/prod — аналогично, с `stage.tfvars` / `prod.tfvars` из
соответствующей директории.

`subnet_id`, `ssh_public_key` и `boot_disk_image_id` в `*.tfvars` — плейсхолдеры,
перед реальным запуском их нужно заменить на актуальные ID из своего облака.
