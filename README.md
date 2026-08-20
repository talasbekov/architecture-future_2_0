# architecture-future_2_0

Проектная работа 11 спринта: кейс компании «Будущее 2.0» — построение
архитектуры данных, self-service витрины и целевой event-driven платформы
на горизонте трансформации в облако.

## Структура репозитория

| Директория | Содержимое |
|---|---|
| [Task1Advanced](Task1Advanced) | Переиспользуемый Terraform-модуль `vm` + окружения dev/stage/prod |
| [Task2Advanced](Task2Advanced) | Terraform с удалённым backend'ом (S3-совместимое хранилище) + пайплайн GitHub Actions (init/plan/apply с approval) |
| [Task3Advanced](Task3Advanced) | C4-модель целевой архитектуры (3 года), карта рисков, план управления рисками |
| [Task4Advanced](Task4Advanced) | Bounded contexts (DDD), Event Storming, каталог агрегатов и событий, обоснование событийного подхода |
| [Task5Advanced](Task5Advanced) | Расширенный технический радар, TCO-анализ, роадмап внедрения Data Mesh |

Каждая директория содержит собственный README/описание с деталями решения.
