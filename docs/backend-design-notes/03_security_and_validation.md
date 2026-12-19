# Security and Validation Logic

Security boundaries and business rules align practically with the current stage of the app. Do not implement complex enterprise IAM; adhere to these foundational structural rules.

## Role-Based Access Boundaries
- Every API endpoint must validate the JWT (or equivalent token) and verify the caller's `role`.
- **Patient endpoints** (e.g., `POST /doses/:id/status`) strictly validate that `userId == Patient.userId`.
- **Provider endpoints** validate that `Provider.id` is authorized to access the requested `Patient.id`.
- **Caregiver endpoints** validate that a valid `CaregiverLink` exists between `Caregiver.userId` and `Patient.id`.

## Entity Creation Permissions
- **Medication Plans**: Only users with the `Healthcare Provider` role can create or modify them.
- **Appointments**: Only users with the `Healthcare Provider` role can schedule appointments.
- **Health Entries**: Only users with the `Patient` role can write `BloodSugar` and `Weight` entries.

## Dose Status & Skipped Reason Rules
- **Dose Updates**: Only the `Patient` can update a scheduled dose to `Taken`, `Skipped`, or `Missed`.
- **Validation Rule**: If a dose status is changed to `Skipped`, the payload should require (or at least accept and store) a `skipped_reason` string. The backend should reject empty reasons if the app enforces this strictly, or nullify the reason if the state changes back.

## Caregiver Code & Linking Rules
- **Generation**: Only a `Patient` can trigger the generation of a Caregiver Invite Code.
- **Code Profile**: Codes should be unique, reasonably short alphanumeric strings (e.g., 6 digits/chars), and may have an expiration (e.g., 24-48 hours).
- **Consumption**: Only a `Caregiver` role user can submit the code. Once successfully consumed, a `CaregiverLink` is created, and the code is invalidated.
- **Monitoring Scope**: The Caregiver receives purely read-only access limited to the data exposed in their simple monitoring flow.

## Provider "Selected Patient" View
- When a Provider selects a patient, the system validates the Provider-Patient relationship. If valid, the backend permits querying the Patient's Medication Plans, Appointments, and Weekly Summary statistics.

## Standard Security
- **Passwords**: Securely hashed (e.g., bcrypt/Argon2) at the API level. Passwords must never be stored or logged in plain text.
- **Tokens**: The JWT payload should carry the `userId` and `role` to avoid excessive database lookups for pure permission routing.
