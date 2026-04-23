# Weekly Summary Logic

The Weekly Summary is a pivotal feature connecting the Patient's adherence data with the Provider's oversight capabilities, as well as providing the Patient with their own performance review.

## Core Computation Window
The summary operates over a strictly defined **7-day adherence logic window** (usually "today minus 6 days" through "today", or a fixed Monday-Sunday calendar week).

## 1. Provider Viewing a Selected Patient
When a Provider views a selected patient, they can select a "Weekly Summary" option. The backend must synthesize and return a precise JSON object containing:

- **target_patient_id**: The ID of the patient being viewed.
- **date_range**: `{ "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }`
- **adherence_data**:
  - `total_doses`: Integer (sum of pending + taken + skipped + missed doses within the window)
  - `taken_count`: Integer
  - `skipped_count`: Integer
  - `missed_count`: Integer
- **skipped_reasons**: An array or grouped set of reasons explicitly extracted from doses marked `SKIPPED`. If a patient skipped 3 doses and gave reasons "Felt nauseous", "Forgot to bring pills", "Felt nauseous", the list should reflect these (optionally grouped by occurrence count).
- **adherence_status_summary**: A short mapped string computed based on the ratio of `taken_count` vs `total_past_doses`.
  - e.g., >80% = "Excellent" or "On Track"
  - 50-80% = "Needs Attention"
  - <50% = "Poor Adherence"

## 2. Patient-Side Weekly Report Relationship
The exact same logic structure applies when the Patient views their own report. The backend should ideally reuse the same underlying service/function:
- `getWeeklySummary(patientId, dateRange)`
- The Provider endpoint maps to `/api/provider/patients/:id/weekly-summary`
- The Patient endpoint maps to `/api/patient/weekly-summary`

## Data Aggregation Details
- Ensure adherence strictly calculates historically. Future scheduled doses within the week (if running mid-week) count towards `total_doses` but should not be penalized as `missed` until their scheduled time elapses.
- The `skipped_reasons` field is critical to the Provider view as it drives medical adjustments. Null reasons should be filtered out.
