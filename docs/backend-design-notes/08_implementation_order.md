# Suggested Implementation Order

For optimal momentum and dependency resolution, it is recommended to implement the backend logic in the following phase order. Claude Code should tackle these strictly chronologically.

## Phase 1: Foundation
1. **Database Schema & ORM Setup**: Implement the entities defined in `05_data_models.md`.
2. **Auth & Identity**: Registration, Login, and JWT generation with role payload.
3. **Role-Based Access Guardrails**: Setup middleware to protect routes based on the 3 roles (`Patient`, `Provider`, `Caregiver`).

## Phase 2: Core Provider-Patient Loop
4. **Provider Patient Management**: Endpoints for Providers to view assigned/linked patients.
5. **Medication Plans**: CRUD operations restricted to the Provider role.
6. **Dose Generation Engine**: Logic to create actual `Dose` records based on the `MedicationPlan` schedule.
7. **Appointments**: Simple CRUD for Providers to schedule visits.

## Phase 3: Patient Actions & Feedback
8. **Dose Status Updates**: The core endpoint for Patients to mark doses as `Taken`, `Skipped`, or `Missed`.
9. **Skipped Reason Logic**: Enforce logic capturing reasons when `status` shifts to `Skipped`.
10. **Health Entries**: CRUD for `BloodSugar` and `Weight` (strictly limited to these two).

## Phase 4: Reporting & Oversight
11. **Weekly Summary Aggregation**: Implement the 7-day adherence calculation logic (total, counts, reasons).
12. **Provider Weekly Summary Endpoint**: Serve the computation to the Provider viewing a selected patient.
13. **Patient Weekly Report Endpoint**: Serve the computation to the Patient for their self-review.

## Phase 5: Caregiver Integration (Simple)
14. **Invite Code Generation**: Patient endpoint to create a time-bound code.
15. **Invite Code Redemption**: Caregiver endpoint to consume the code and bind a `CaregiverLink`.
16. **Caregiver Monitoring Endpoint**: Read-only extraction of the patient's basic adherence and health data.
