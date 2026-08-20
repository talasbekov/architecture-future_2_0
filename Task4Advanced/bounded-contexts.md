# Task 4.1 — Bounded Contexts (DDD)

## Домены и границы контекстов

| Bounded Context | Подразделение | Ответственность | Явно НЕ входит |
|---|---|---|---|
| **Patient Care** | Клиники | Регистрация пациентов, приёмы, эпизоды лечения, назначения | Хранение сырых мед. карт/истории болезни как аналитического источника — они остаются операционными данными, не публикуются в витрины |
| **AI Diagnostics** | ИИ-компания | Диагностические исследования, инференс моделей, результаты для врача | Публикация текстов/изображений исследований наружу — наружу идёт только факт `DiagnosticStudyCompleted` с бизнес-метаданными |
| **Fintech / Banking** | Финтех-компания | Счета, кредитные договоры, платежи, банковские продукты | Логика скидок/тарифов для мед. услуг — это ответственность Patient Care/HQ |
| **Corporate / HQ** | Головной офис | Персонал (HR), инвентаризация, консолидированная фин. отчётность группы | Операционные данные клиник и финтеха — только агрегаты для отчётности |
| **Partner Integration** | Головной офис (интеграционная функция) | Взаимодействие с фарм-компаниями и производителем оборудования | Прямой доступ партнёров к внутренним доменам — только через ACL/события |
| **Data Platform** (supporting) | Головной офис / платформенная команда | Event Backbone, Schema Registry, Data Catalog, IAM | Бизнес-логика доменов — платформа не содержит доменных правил |
| **Self-Service Analytics** (generic/consumer) | Головной офис | Витрина данных, конструктор отчётов, семантический слой | Медицинские карты, истории болезни, результаты исследований — исключены по требованию бизнеса |

## Context Map

Типы связей: **Partnership** (совместная эволюция), **Customer/Supplier**
(потребитель зависит от поставщика, у поставщика приоритет), **Conformist**
(потребитель принимает модель поставщика как есть), **ACL**
(анти-коррупционный слой транслирует чужую модель), **OHS/PL** (Open Host
Service + Published Language — публичный контракт событий).

```mermaid
flowchart TB
    subgraph Core["Core domains"]
        PC["Patient Care"]
        AI["AI Diagnostics"]
        FT["Fintech / Banking"]
    end

    subgraph Supporting["Supporting domains"]
        HQ["Corporate / HQ"]
        PI["Partner Integration"]
    end

    subgraph Generic["Generic / Platform"]
        DP["Data Platform<br/>(Event Backbone, Catalog, IAM)"]
        SS["Self-Service Analytics"]
    end

    subgraph Legacy["Legacy (compatibility bridge)"]
        DWH["DWH (MSSQL)"]
        CAMEL["ESB Camel"]
    end

    PC -- "OHS/PL: PatientRegistered,<br/>TreatmentEpisodeClosed" --> DP
    AI -- "OHS/PL: DiagnosticStudyCompleted" --> DP
    FT -- "OHS/PL: LoanAgreementCreated,<br/>PaymentProcessed" --> DP
    HQ -- "OHS/PL: StaffChanged,<br/>InventoryAdjusted" --> DP
    PI -- "OHS/PL: SupplyShipmentReceived,<br/>DeviceTelemetryReceived" --> DP

    PC <-- "Partnership: пациент → диагностика → лечение" --> AI
    PC -- "Customer/Supplier: биллинг эпизода лечения" --> FT

    DP -- "публикует доменные события" --> SS
    SS -. "ЗАПРЕЩЕНО: мед.карты, история болезни,<br/>результаты исследований" .-> PC
    SS -. "ЗАПРЕЩЕНО" .-> AI

    DP -- "ACL: события → legacy-протокол" --> CAMEL
    CAMEL -- "Conformist: легаси-потребители" --> DWH
    DWH -- "batch, deprecated path" --> SS

    PI -- "ACL: внешние партнёры не видят внутреннюю модель" --> DP
```

**Почему так:**
- *Patient Care*, *AI Diagnostics*, *Fintech* — core domains: именно здесь
  конкурентное отличие компании (медицина + ИИ + финансы в одной
  экосистеме).
- *Corporate/HQ* и *Partner Integration* — supporting: важны, но не
  уникальны, могут по частям использовать типовые решения.
- *Data Platform* и *Self-Service Analytics* — generic/platform: инструмент
  для всех доменов, не содержит доменной логики сам по себе.
- Legacy DWH/Camel сознательно выведены в отдельный контур: с ними
  работают только через ACL, чтобы их модель ("всё в одной DWH-схеме") не
  просачивалась в новые домены (см.
  [justification.md](justification.md)).
