# Frontend Integration Notes

The existing Flutter application dictates how the backend must expose its data.

## Provider Flow Expectations
1. **Patient List**: The UI expects a list of linked patients upon Provider login/dashboard load.
2. **Selected Patient View**: Upon tapping a patient, the UI provides actions:
   - **"Add Medication Plan"**: Expects a `POST` endpoint accepting drug name, dosage, and schedule.
   - **"Appointment"**: Expects a `POST` endpoint accepting datetime and notes.
   - **"Weekly Summary"**: Expects a `GET` endpoint returning the 7-day adherence math (Taken, Skipped, Missed), total doses, and an array of extracted skipped reasons.

## Patient Flow Expectations
1. **Timeline/Schedule View**: The UI relies on `Dose` records being physically generated and queryable for specific days (e.g., "today's doses", "tomorrow's doses").
2. **Actioning Doses**: Tapping a dose updates its status. If `Skipped` is selected, the UI prompts for a reason, which is sent strictly bound to the status update.
3. **Health Logging**: The UI explicitly has two distinct flows: Blood Sugar logging and Weight logging. Expect separate, distinct API endpoints matching these models.
4. **Caregiver Management**: The UI has a button to "Generate Invite Code" which needs to return a short, readable string.

## Caregiver Flow Expectations
1. **Onboarding**: A simple text field to enter the 6-character code.
2. **Dashboard**: A minimalistic view (often accessed through a 'settings' or 'linked accounts' style page) that maps entirely to a single compound `GET /api/caregiver/monitoring-data` payload. Do not build complex paginated tabs for the caregiver.

## General Response Formatting
Ensure responses are properly wrapped (e.g., `{ "data": { ... }, "meta": { ... } }`) and errors use standardized descriptive codes (e.g., `401 Unauthorized`, `403 Forbidden`, `422 Unprocessable Entity` for validation).
