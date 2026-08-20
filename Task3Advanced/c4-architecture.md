# Task 3.1 — Целевая архитектура «Будущее 2.0» (горизонт 3 года)

Диаграммы в нотации C4 (Context → Container → Component), синтаксис Mermaid
(рендерится нативно на GitHub).

## Уровень 1. System Context

Целевая модель: домены (клиники, финтех, ИИ, головной офис) — автономные
системы, взаимодействующие через события. DWH и Camel остаются только как
«мосты совместимости» для ещё не мигрированных легаси-потребителей.

```mermaid
C4Context
    title Future 2.0 — System Context (горизонт 3 года)

    Person(employee, "Бизнес-пользователь", "Аналитик/менеджер в любом домене")
    Person(clinician, "Врач / оператор клиники", "Работает с пациентами и исследованиями")
    Person(patient, "Пациент / клиент", "Медицинские и финансовые услуги")
    Person(regulator, "Аудитор / регулятор", "Проверка комплаенса мед. и фин. данных")

    System(portal, "Self-Service Data Portal", "Витрина данных: отчёты и конструктор отчётов по бизнес-показателям, в рамках прав доступа")
    System(clinicalDomain, "Clinical / Patient Domain", "Регистрация пациентов, лечение, взаимодействие с ИИ-диагностикой")
    System(aiDomain, "AI Diagnostics Domain", "ИИ-сервисы постановки диагноза по мед. данным")
    System(fintechDomain, "Fintech Domain", "Кредиты, счета, платежи, банковская лицензия")
    System(corpDomain, "Corporate / HQ Domain", "Персонал, инвентаризация, фин. отчётность группы")
    System(partnerDomain, "Partner Domains", "Фарм. компании и производитель оборудования (новые интеграции)")

    System(eventBackbone, "Event Backbone", "Каталог схем, топики доменных событий, DLQ")
    SystemDb_Ext(legacyDwh, "Legacy DWH (MSSQL)", "Мост совместимости на время миграции")

    Rel(employee, portal, "Строит отчёты, смотрит витрины", "HTTPS")
    Rel(clinician, clinicalDomain, "Ведёт приём, назначения", "UI")
    Rel(patient, fintechDomain, "Оплата, кредит", "UI/API")
    Rel(patient, clinicalDomain, "Лечение, исследования", "UI")
    Rel(regulator, portal, "Проверка отчётности", "HTTPS, аудит-лог")

    Rel(clinicalDomain, eventBackbone, "PatientRegistered, TreatmentCompleted", "события")
    Rel(aiDomain, eventBackbone, "DiagnosticStudyCompleted", "события")
    Rel(fintechDomain, eventBackbone, "LoanAgreementCreated, PaymentProcessed", "события")
    Rel(corpDomain, eventBackbone, "StaffChanged, InventoryUpdated", "события")
    Rel(partnerDomain, eventBackbone, "SupplyEvent, DeviceTelemetry", "события")

    Rel(eventBackbone, portal, "Потоковые/батчевые витрины (без мед.карт и результатов исследований)", "стриминг + ETL")
    Rel(eventBackbone, legacyDwh, "Анти-коррупционный слой (ACL)", "совместимость на время миграции")
    Rel(legacyDwh, portal, "Историческая отчётность (deprecated path)", "batch, снижается по мере миграции")

    UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")
```

**Ключевое архитектурное решение:** «витрина данных» (Self-Service Data
Portal) никогда не читает медицинские карты, истории болезни и результаты
исследований — эти данные физически не публикуются доменом Clinical/AI в
аналитические топики/витрины. Портал работает только с обезличенными
агрегатами и бизнес-метриками, разрешёнными для аналитики.

## Уровень 2. Container — Self-Service Data Portal

```mermaid
C4Container
    title Self-Service Data Portal — Containers

    Person(employee, "Бизнес-пользователь")

    System_Boundary(portal, "Self-Service Data Portal") {
        Container(webUi, "Portal Web UI", "React/TS", "Готовые дашборды + drag-n-drop конструктор отчётов")
        Container(reportApi, "Report / Query Service", "Go/Java", "Строит запросы к семантическому слою, применяет RBAC/ABAC")
        Container(semanticLayer, "Semantic Layer", "dbt / Cube.js-подобный", "Единые метрики и измерения поверх доменных витрин")
        Container(catalogSvc, "Data Catalog Service", "OpenMetadata/DataHub", "Поиск наборов данных, владелец, SLA, теги чувствительности")
        ContainerDb(marts, "Domain Data Marts", "ClickHouse / BigQuery-совместимое хранилище", "Батчевые и потоковые витрины по доменам")
        Container(accessSvc, "Access Control Service", "IAM интеграция", "Уровни доступа по домену/роли/атрибуту данных")
    }

    System_Ext(eventBackbone, "Event Backbone", "Доменные события")
    System_Ext(idp, "Corporate IdP / IAM", "SSO, роли, атрибуты доступа")

    Rel(employee, webUi, "Смотрит/строит отчёты", "HTTPS")
    Rel(webUi, reportApi, "Запросы отчётов", "GraphQL/REST")
    Rel(reportApi, accessSvc, "Проверка прав", "gRPC")
    Rel(reportApi, semanticLayer, "Метрики/измерения", "SQL")
    Rel(semanticLayer, marts, "Читает витрины", "SQL")
    Rel(reportApi, catalogSvc, "Метаданные наборов данных", "REST")
    Rel(marts, eventBackbone, "Наполняются потоками доменных событий", "стриминг ETL")
    Rel(accessSvc, idp, "Роли и атрибуты пользователя", "OIDC")

    UpdateLayoutConfig($c4ShapeInRow="3", $c4BoundaryInRow="1")
```

Важно: `Domain Data Marts` заполняются только теми событиями/полями,
которые домен явно опубликовал как «безопасные для аналитики» — на уровне
контракта события (см. `Task4Advanced/events.md`) это гарантируется тем, что
события клинического домена не содержат PHI (медицинские карты, результаты
исследований), а только бизнес-факты (например, `TreatmentEpisodeClosed` с
кодом типа лечения, без содержимого истории болезни).

## Уровень 3. Component — Report / Query Service

```mermaid
C4Component
    title Report / Query Service — Components

    Container_Boundary(reportApi, "Report / Query Service") {
        Component(queryBuilder, "Query Builder", "Компонент", "Преобразует конструктор пользователя в запрос к семантическому слою")
        Component(rbacFilter, "RBAC/ABAC Filter", "Компонент", "Применяет ограничения на домены/поля/строки по правам пользователя")
        Component(scheduler, "Report Scheduler", "Компонент", "Периодическая генерация и рассылка отчётов")
        Component(exporter, "Exporter", "Компонент", "Экспорт в PDF/XLSX/API")
        Component(auditLogger, "Audit Logger", "Компонент", "Логирование обращений к чувствительным доменам для регулятора")
    }

    Component_Ext(semanticLayer, "Semantic Layer")
    Component_Ext(accessSvc, "Access Control Service")

    Rel(queryBuilder, rbacFilter, "Передаёт черновой запрос")
    Rel(rbacFilter, accessSvc, "Получает разрешённые домены/поля")
    Rel(rbacFilter, semanticLayer, "Отправляет отфильтрованный запрос")
    Rel(scheduler, queryBuilder, "Инициирует построение отчёта по расписанию")
    Rel(queryBuilder, exporter, "Передаёт результат")
    Rel(rbacFilter, auditLogger, "Пишет факт обращения")
```

## Как меняются ключевые системы при масштабировании

| Система | Сейчас | Через 3 года |
|---|---|---|
| DWH (MSSQL 2008) | Центр бизнес-логики и интеграции | Только read-only мост совместимости для остатков легаси-отчётности; новая бизнес-логика в DWH не добавляется |
| Power BI + кастомизации | Прямые запросы к DWH | Подключается к Self-Service Portal / Semantic Layer, а не напрямую к DWH |
| PowerBuilder UI клиник | Монолитный клиент операторов | Заменён доменным Clinical UI, публикующим события в Event Backbone |
| ESB (Apache Camel) | Точечные синхронные интеграции | Остаётся как ACL (анти-коррупционный слой) для внешних легаси-систем (фарм-партнёры, устройства), не на критическом пути |
| ИИ-сервисы (Python) | Отдельные скрипты, интеграция через DWH/Camel | Полноценный домен, публикует `DiagnosticStudyCompleted` в Event Backbone, подписывается на `PatientRegistered` |
| Финтех (Go/Java) | Частично завязан на DWH бизнес-логику | Автономный домен с своей БД, публикует события, DWH не участвует в его runtime-логике |
| Новые домены (фарм., электроника) | Отсутствуют | Подключаются как новые издатели/подписчики событий через тот же Event Backbone + Schema Registry, без изменений в DWH |
