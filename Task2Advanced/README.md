# Task 2. Интеграция с CI/CD и удалённым хранением состояния

Terraform-конфигурация (переиспользует модуль `vm` из
[Task1Advanced](../Task1Advanced)) с backend'ом в S3-совместимом хранилище
(Yandex Object Storage) и пайплайном GitHub Actions с ручным approval на
`apply`.

## Структура

```
Task2Advanced/
├── backend.tf        # backend "s3" → Yandex Object Storage
├── versions.tf       # провайдер yandex, required_version >= 1.6
├── variables.tf
├── main.tf           # module "vm" из Task1Advanced/modules/vm
└── envs/
    ├── dev.tfvars
    ├── stage.tfvars
    └── prod.tfvars
```

Сам пайплайн лежит в корне репозитория —
[`.github/workflows/terraform.yml`](../.github/workflows/terraform.yml).
Это не произвольный выбор: GitHub Actions читает описания workflow только
из каталога `.github/workflows/` **в корне репозитория**, вложенный
`Task2Advanced/.github/workflows/` просто игнорировался бы и пайплайн
никогда бы не запустился. Поэтому файл один, в рабочем месте, а
относящийся к нему Terraform-код — здесь, в `Task2Advanced/`
(пайплайн и работает именно с этой директорией через `TF_WORKDIR`).

## Удалённое состояние

`backend.tf` описывает `backend "s3"`, указывающий на Yandex Object Storage
(S3-совместимый endpoint `storage.yandexcloud.net`). Бакет `future20-terraform-state`
должен быть создан заранее (вручную либо отдельным bootstrap-стеком — сам
backend не может создать бакет, в котором лежит его собственное состояние).

Ключ состояния (`key`) переопределяется на каждый запуск через
`-backend-config="key=envs/<env>/terraform.tfstate"`, поэтому у dev/stage/prod
не пересекающиеся state-файлы в одном бакете.

Учётные данные для доступа к бакету (`AWS_ACCESS_KEY_ID` /
`AWS_SECRET_ACCESS_KEY` — статический ключ сервисного аккаунта Yandex Cloud)
**не хранятся в коде**, а прокидываются в раннер только как GitHub Secrets.
Локальный state после первого `terraform init` не создаётся.

Так как у Object Storage нет встроенного лока состояния (аналога DynamoDB),
конкурентные запуски исключаются на уровне CI: у `plan`/`apply` job'ов задана
`concurrency.group` = `terraform-<environment>`, поэтому для одного окружения
одновременно не может выполняться больше одного пайплайна.

## Пайплайн (`.github/workflows/terraform.yml`)

Два job'а:

1. **`plan`** — запускается на каждый PR, затрагивающий `Task2Advanced/**`
   или подключаемый модуль, и на `push` в `main`:
   - `terraform fmt -check -recursive` — проверка форматирования;
   - `terraform init` с backend-config под нужное окружение;
   - `terraform validate`;
   - `terraform plan -var-file=envs/<env>.tfvars -out=tfplan`;
   - план сохраняется как artifact (не публикуется в код).

   Отдельно обрабатывается ситуация, когда секреты доступа в репозитории
   ещё не заведены (например, при проверке кода в форке): шаг
   «Проверить, настроены ли секреты доступа» определяет это заранее, и
   тогда вместо обращения к удалённому состоянию выполняются только
   `fmt -check`, `init -backend=false` и `validate`. Пайплайн при этом
   честно проверяет код и завершается успешно, а не падает с ошибкой
   поиска credentials. Как только секреты заведены — та же самая ветка
   пайплайна автоматически начинает работать с удалённым состоянием.

2. **`apply`** — запускается только вручную через `workflow_dispatch`
   (выбор окружения из `choice`-input `dev/stage/prod`), зависит от `plan`
   и привязан к **GitHub Environment** с именем окружения. На этом
   Environment настраиваются protection rules (`Required reviewers`) —
   то есть `apply` физически не может выполниться без ручного approval
   человеком с доступом к нужному окружению. Применяется именно тот план,
   что был согласован на шаге `plan` (скачивается artifact `tfplan`), а не
   пересчитывается заново — исключает TOCTOU между plan и apply.

### Изоляция и безопасность

- Секреты (S3-ключи, YC IAM-токен) — только в `secrets.*`, в логах не
  светятся (GitHub маскирует значения secrets автоматически).
- `apply` не доступен из обычного `pull_request`-триггера — только из
  `workflow_dispatch`, что не даёт форкам/чужим PR инициировать apply.
- У каждого окружения (`dev`/`stage`/`prod`) — свой GitHub Environment со
  своим набором reviewer'ов и, при необходимости, своими secrets
  (например, разные service account'ы Yandex Cloud с ограниченными правами
  под конкретное окружение).
- `.tfvars` не содержат секретов — только идентификаторы ресурсов
  (subnet_id, image_id) и публичные SSH-ключи.

## Как запустить локально (для отладки)

```bash
cd Task2Advanced
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export YC_TOKEN=...

terraform init -backend-config="key=envs/dev/terraform.tfstate"
terraform plan  -var-file=envs/dev.tfvars
terraform apply -var-file=envs/dev.tfvars
```
