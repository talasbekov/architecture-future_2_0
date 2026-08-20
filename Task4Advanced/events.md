# Task 4 — Каталог доменных событий

Формат контракта: `eventName`, `sourceContext`, семантика, минимальные поля.
Все события — **факты в прошедшем времени**, неизменяемы, версионируются
через Schema Registry (см. [justification.md](justification.md)).

## Patient Care

### `PatientRegistered`
- **Источник:** Patient Care
- **Семантика:** новый пациент зарегистрирован в системе клиники.
- **Контракт:** `patientId`, `clinicId`, `registeredAt`, `patientSegment`
  (без ФИО/контактов в аналитическом потоке — только в операционном).

### `TreatmentEpisodeOpened`
- **Источник:** Patient Care
- **Семантика:** открыт новый эпизод лечения.
- **Контракт:** `episodeId`, `patientId`, `clinicId`, `treatmentTypeCode`,
  `openedAt`.

### `TreatmentEpisodeClosed`
- **Источник:** Patient Care
- **Семантика:** эпизод лечения завершён (бизнес-факт для отчётности и
  биллинга; без содержимого истории болезни).
- **Контракт:** `episodeId`, `patientId`, `closedAt`, `outcomeCode`.

## AI Diagnostics

### `DiagnosticStudyRequested`
- **Источник:** AI Diagnostics
- **Семантика:** запрошено ИИ-исследование по эпизоду лечения.
- **Контракт:** `studyId`, `episodeId`, `studyTypeCode`, `requestedAt`.

### `DiagnosticStudyCompleted`
- **Источник:** AI Diagnostics
- **Семантика:** ИИ завершил анализ, доступен бизнес-результат (пример из
  ТЗ: «Пройдено исследование ИИ»).
- **Контракт:** `studyId`, `episodeId`, `modelVersion`, `confidenceScore`,
  `conclusionCode`, `completedAt`. **Не включает** снимки/тексты
  заключения.

## Fintech / Banking

### `AccountOpened`
- **Источник:** Fintech
- **Контракт:** `accountId`, `customerId`, `accountType`, `openedAt`.

### `LoanAgreementCreated`
- **Источник:** Fintech
- **Семантика:** пример из ТЗ («Создан кредитный договор»).
- **Контракт:** `loanId`, `customerId`, `amount`, `currency`, `termMonths`,
  `createdAt`.

### `PaymentProcessed`
- **Источник:** Fintech
- **Контракт:** `paymentId`, `accountId`, `amount`, `currency`, `status`,
  `processedAt`, `idempotencyKey`.

## Corporate / HQ

### `StaffChanged`
- **Источник:** Corporate/HQ
- **Контракт:** `staffId`, `department`, `changeType`
  (`Hired`/`RoleChanged`/`Terminated`), `effectiveAt`.

### `InventoryAdjusted`
- **Источник:** Corporate/HQ
- **Контракт:** `itemId`, `locationId`, `delta`, `reasonCode`,
  `adjustedAt`.

## Partner Integration

### `SupplyShipmentReceived`
- **Источник:** Partner Integration
- **Контракт:** `shipmentId`, `partnerId`, `locationId`, `receivedAt`,
  `itemsSummary`.

### `DeviceTelemetryReceived`
- **Источник:** Partner Integration
- **Контракт:** `deviceId`, `locationId`, `metricSnapshot`,
  `observedAt`.

## Кросс-доменные подписки (кто на что подписан)

| Событие | Источник | Подписчики |
|---|---|---|
| `PatientRegistered` | Patient Care | Corporate/HQ (отчётность по потоку пациентов), Self-Service Analytics |
| `TreatmentEpisodeClosed` | Patient Care | Fintech (биллинг эпизода), Self-Service Analytics |
| `DiagnosticStudyCompleted` | AI Diagnostics | Patient Care (обновление эпизода), Self-Service Analytics |
| `LoanAgreementCreated` | Fintech | Corporate/HQ (консолидированная фин. отчётность), Self-Service Analytics |
| `PaymentProcessed` | Fintech | Corporate/HQ, Self-Service Analytics |
| `InventoryAdjusted` | Corporate/HQ | Self-Service Analytics |
| `SupplyShipmentReceived` | Partner Integration | Corporate/HQ (инвентаризация), Self-Service Analytics |
| `DeviceTelemetryReceived` | Partner Integration | AI Diagnostics (контроль оборудования), Self-Service Analytics |

Все подписки на `Self-Service Analytics` проходят через Data Platform
(Event Backbone + фильтр PHI-полей) — портал никогда не подписывается на
исходные топики доменов напрямую.
