# Role Behavior and Permissions

The backend enforces strict access and behavioral boundaries tailored to each of the three active roles. 

## 1. Patient
**What they can see:**
- Their own personal information, timeline, and dashboard.
- Their active Medication Plans and generated Doses.
- Their own upcoming Appointments.
- Their historical Health statistics (Weight and Blood Sugar).

**What they can do/update:**
- Mark Dose statuses (`Taken`, `Skipped`, `Missed`).
- Provide a `skipped_reason` when marking a dose as Skipped.
- Record new health entries for Blood Sugar and Weight.
- Send a Caregiver link request using the target user's visible numeric ID.
- Approve or reject incoming Caregiver link requests.
- Update their own basic profile and security settings.

**What they cannot access:**
- They cannot see data belonging to other Patients.
- They cannot self-prescribe or create new Medication Plans.
- They cannot alter the structural schedules of Provider-created plans.

## 2. Healthcare Provider
**What they can see:**
- The list of Patients explicitly assigned to or registered under them.
- Selected Patient details, specifically their Medication Plans, Health Entries (Blood Sugar/Weight), Appointments, and **Weekly Summaries**.

**What they can do/update:**
- **Add Medication Plan**: Create medication regimens for a selected patient.
- **Appointment**: Schedule new appointments for a selected patient.
- **Weekly Summary**: Request/load adherence summaries for a selected patient (viewing Taken/Skipped/Missed counts and skipped reasons).

**What they cannot access:**
- They cannot mark individual dose statuses on behalf of the patient.
- They cannot manage or view the patient's Caregiver links.

## 3. Caregiver Capabilities (Role-less)
*Note: A separate "Caregiver" role is NOT required. Any normal Patient account can utilize these capabilities if they establish an approved `CaregiverLink` to another patient.*

**What they can see:**
- **Read-only** access to the linked Patient's adherence data and basic health entries (Blood Sugar/Weight).
- A simplified settings-based monitoring view (no complex dashboards).

**What they can do/update:**
- Send a Patient link request using the target Patient's visible numeric ID.
- Approve or reject incoming Patient link requests.
- Update their own basic profile.

**What they cannot access:**
- They cannot create or edit Medication Plans.
- They cannot create Appointments.
- They cannot mark doses or alter the Patient's records.
- They cannot view full provider notes if restricted.
