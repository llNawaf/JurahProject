# Current Feature Logic Structure

This document outlines the core operational flows for the current features.

## 1. Authentication & Account Handling
- Standard email/password based auth.
- Roles are assigned during or immediately post-registration (`Patient`, `Provider`, `Caregiver`).
- Login returns an access token encompassing the user's role and primary identifier.

## 2. Role-Based Access
## 3. Caregiver Link Request & Approval Flow
- **Note on Roles**: A separate "Caregiver" role is NOT required. Any active User/Patient account can send or receive a request. The ability to monitor depends entirely on the existence of an `ACTIVE` `CaregiverLink`.
- **Initiate Request (Any User)**: `POST /api/caregiver/request` (Payload: `{ "target_patient_identifier": "3" }`) -> Looks up target profile by their `patient_identifier` and creates a `PENDING` `CaregiverLink` record.
- **Respond to Request**: `PATCH /api/caregiver/request/:id` (Payload: `{ "status": "ACTIVE" | "REJECTED" }`) -> Only the target receiving party can approve or reject the link.
- **Fetch Monitoring Data**: `GET /api/caregiver/monitoring-data` -> Loads simplified patient adherence/health overview strictly based on an `ACTIVE` `CaregiverLink` where the requesting user's `id` matches `caregiver_user_id`.

## 4. Provider Actions (Add Medication Plan & Appointment)
- **Add Plan**: `POST /api/provider/patients/:id/medication-plans` payload includes exact drug details and schedule logic. The backend parses the schedule and generates the immediate upcoming `Dose` records.
- **Schedule Appointment**: `POST /api/provider/patients/:id/appointments` creates the Appt record visible to both provider and patient.

## 5. Dose Status Updates (Taken / Skipped / Missed) & Skipped Reasons
- `PATCH /api/patient/doses/:id`
- Payload: `{ "status": "Taken|Skipped|Missed", "skipped_reason": "string (optional unless status=Skipped)" }`.
- Logic: Updates the specific dose. If `Skipped`, binds the `skipped_reason` to the dose record. Overrides past reasons if changed.

## 6. Weekly Summary (Provider & Patient)
- **Provider viewing Selected Patient**: `GET /api/provider/patients/:id/weekly-summary?date=YYYY-MM-DD`
- **Patient viewing own report**: `GET /api/patient/weekly-summary?date=YYYY-MM-DD`
- **Logic**: 
  - Resolves the preceding 7 days from the provided date.
  - Fetches all `Dose` records in that window for the patient.
  - Calculates `total`, `taken`, `skipped`, and `missed` counts.
  - Aggregates all `skipped_reason` strings from skipped doses.
  - Generates a "short adherence status summary" string (e.g., "Good", "Needs Attention", "Poor") based on percentage formulas.

## 7. Health Page Logic (Strictly Limited)
- **Endpoints**: Simple CRUD solely for `BloodSugar` and `Weight` entities.
- **No other metrics**: The logic strictly processes only these two types of data points. If a payload suggests e.g. Heart Rate, the backend rejects it.
