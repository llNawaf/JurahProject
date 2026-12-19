# Assumptions & Boundaries

To prevent scope creep and over-engineering, the following boundaries must be strictly observed.

## Confirmed Scope Inclusions
- The system operates strictly with 3 user roles: `Patient`, `Healthcare Provider`, `Caregiver`.
- Adherence logic relies definitively on `Taken`, `Skipped`, and `Missed` states.
- `Skipped reason` must be tracked and surfaced specifically in the Weekly Summary.
- The Weekly Summary calculates backwards across a rolling 7-day window.
- Health tracking strictly involves `BloodSugar` and `Weight`.

## Operational Assumptions
- **Authentication**: Stateless JWT-based authentication via headers (`Authorization: Bearer <token>`) is preferred over session cookies for mobile API interaction.
- **Provider-Patient Linking**: The mechanism attaching a Patient to a Healthcare Provider at registration or post-registration is assumed to be an existing administrative function or invite link, outside the core day-to-day app flow documented here.

## Intentionally NOT Included (Out of Scope)
- **Complex Chat / Messaging**: Do not build in-app messaging between Patients, Providers, or Caregivers.
- **Advanced Exporting**: Do not build PDF generation or complex CSV reporting systems.
- **Billing / Insurance / EMR Syncing**: No HL7/FHIR integration, insurance verification, or payment processing logic should be built.
- **Other Health Metrics**: Do not build tables or endpoints for Heart Rate, Blood Pressure, Sleep, Steps, etc.
- **Caregiver Mutation**: The Caregiver has zero write permissions outside of managing their own login profile. They cannot mark doses, set appointments, or chat with the provider.
