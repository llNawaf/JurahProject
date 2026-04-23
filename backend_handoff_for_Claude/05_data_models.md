# Data / Entity Structure

Implement only these practical entities/models. Do not over-expand or guess future tracking requirements.

## Core Identity
**User**
- `id` (UUID/PK)
- `email` (String, Unique)
- `password_hash` (String)
- `role` (Enum: `PATIENT`, `PROVIDER`, `CAREGIVER`)
- `created_at`, `updated_at`

## Role Profiles
**Patient**
- `id` (UUID/PK)
- `patient_identifier` (String, Unique, NOT NULL) - Auto-generated simple numeric sequence ('1', '2', '3') for provider lookup AND caregiver linking. Existing NULL rows must be backfilled safely using this format.
- `user_id` (FK -> User.id)
- `first_name`, `last_name`
- `date_of_birth`

**HealthcareProvider**
- `id` (UUID/PK)
- `user_id` (FK -> User.id)
- `first_name`, `last_name`
- `specialty`

**CaregiverLink**
- `id` (UUID/PK)
- `patient_id` (FK -> Patient.id)
- `caregiver_user_id` (FK -> User.id)
- `status` (Enum: `PENDING`, `ACTIVE`, `REJECTED`, `REVOKED`)
- `initiated_by` (Enum: `PATIENT`, `CAREGIVER`)
- `created_at`

## App Logic Entities
**MedicationPlan**
- `id` (UUID/PK)
- `patient_id` (FK -> Patient.id)
- `provider_id` (FK -> HealthcareProvider.id, nullable if self-added but usually required via Provider flow)
- `medication_name` (String)
- `dosage` (String)
- `schedule_rules` (JSON/String defining frequency)

**Dose**
- `id` (UUID/PK)
- `medication_plan_id` (FK -> MedicationPlan.id)
- `scheduled_time` (DateTime)
- `status` (Enum: `PENDING`, `TAKEN`, `SKIPPED`, `MISSED`)
- `skipped_reason` (Text, nullable)
- `actioned_at` (DateTime, nullable)

**Appointment**
- `id` (UUID/PK)
- `patient_id` (FK -> Patient.id)
- `provider_id` (FK -> HealthcareProvider.id)
- `date_time` (DateTime)
- `notes` (Text, nullable)

## Health Metrics (Restricted scope)
**BloodSugarEntry**
- `id` (UUID/PK)
- `patient_id` (FK -> Patient.id)
- `value` (Float)
- `unit` (String, e.g., 'mg/dL' or 'mmol/L')
- `timestamp` (DateTime)
- `next_measurement` (DateTime, nullable)
- `notes` (Text, nullable)

**WeightEntry**
- `id` (UUID/PK)
- `patient_id` (FK -> Patient.id)
- `value` (Float)
- `unit` (String, e.g., 'kg' or 'lbs')
- `target_weight` (Float, nullable)
- `timestamp` (DateTime)
- `next_measurement` (DateTime, nullable)
- `notes` (Text, nullable)

*(Note: "Weekly Summary/Report" is generally computed on-the-fly rather than persisted, unless caching is heavily required. See `06_weekly_summary_logic.md`)*
