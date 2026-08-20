# Task 4.2 — Event Storming (целевая событийная архитектура)

Обозначения: 🟧 команда, 🟨 событие (оранжевый в классическом ES — здесь
жёлтый), 🟦 read model/политика, 🟩 актор.

```mermaid
flowchart LR
    subgraph PatientCare["Patient Care"]
        direction TB
        actClin["🟩 Оператор клиники"] --> cmdReg["🟧 RegisterPatient"]
        cmdReg --> evReg["🟨 PatientRegistered"]
        actClin --> cmdOpen["🟧 OpenTreatmentEpisode"]
        cmdOpen --> evOpen["🟨 TreatmentEpisodeOpened"]
        actClin --> cmdClose["🟧 CloseTreatmentEpisode"]
        cmdClose --> evClose["🟨 TreatmentEpisodeClosed"]
    end

    subgraph AIDiag["AI Diagnostics"]
        direction TB
        polReq["🟦 Policy: эпизод открыт → запросить исследование"]
        cmdStudy["🟧 RequestDiagnosticStudy"] --> evStudyReq["🟨 DiagnosticStudyRequested"]
        evStudyReq --> cmdRun["🟧 RunAiInference"]
        cmdRun --> evStudyDone["🟨 DiagnosticStudyCompleted"]
    end

    subgraph Fintech["Fintech / Banking"]
        direction TB
        polBill["🟦 Policy: эпизод закрыт → выставить счёт"]
        cmdBill["🟧 CreateInvoice / LoanAgreement"] --> evLoan["🟨 LoanAgreementCreated"]
        cmdPay["🟧 ProcessPayment"] --> evPay["🟨 PaymentProcessed"]
    end

    subgraph HQ["Corporate / HQ"]
        direction TB
        cmdInv["🟧 AdjustInventory"] --> evInv["🟨 InventoryAdjusted"]
        readAgg["🟦 Read Model: консолидированная<br/>фин. отчётность"]
    end

    subgraph Analytics["Self-Service Analytics"]
        direction TB
        readPortal["🟦 Доменные витрины<br/>(без PHI)"]
    end

    evOpen --> polReq --> cmdStudy
    evStudyDone --> evOpen
    evClose --> polBill --> cmdBill
    evLoan --> cmdPay

    evReg --> readPortal
    evClose --> readPortal
    evStudyDone --> readPortal
    evLoan --> readPortal
    evPay --> readPortal
    evInv --> readPortal
    evLoan --> readAgg
    evPay --> readAgg
    evInv --> readAgg
```

## Хронология "горячей точки" — пациент → диагностика → лечение → оплата

1. 🟩 Оператор клиники → 🟧 `RegisterPatient` → 🟨 `PatientRegistered`
2. 🟩 Оператор клиники → 🟧 `OpenTreatmentEpisode` → 🟨 `TreatmentEpisodeOpened`
3. 🟦 Policy (эпизод открыт) → 🟧 `RequestDiagnosticStudy` (AI Diagnostics) → 🟨 `DiagnosticStudyRequested`
4. AI-модель → 🟧 `RunAiInference` → 🟨 `DiagnosticStudyCompleted`
5. Врач подтверждает заключение → эпизод обновляется → 🟧 `CloseTreatmentEpisode` → 🟨 `TreatmentEpisodeClosed`
6. 🟦 Policy (эпизод закрыт) → Fintech 🟧 `CreateInvoice`/`LoanAgreementCreated` → 🟨 `LoanAgreementCreated` (если лечение в кредит)
7. 🟧 `ProcessPayment` → 🟨 `PaymentProcessed`
8. Все 🟨-события из шагов 1–7 асинхронно долетают до Self-Service
   Analytics через Event Backbone и обновляют доменные витрины — без
   синхронной зависимости шага 8 от шагов 1–7.

Именно эта цепочка демонстрирует, зачем нужна событийная модель: пять
разных команд/доменов (клиника, ИИ, финтех, HQ, аналитика) реагируют на
факты независимо, без единого координирующего скрипта в DWH/Camel.
