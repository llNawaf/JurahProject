# Jurah — Medication Management App

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Auth%20%2B%20Postgres%20%2B%20RLS-3FCF8E?logo=supabase&logoColor=white)

Jurah (جرعة, "dose") helps patients follow their medication schedule and lets their healthcare provider see how well they are keeping to it. It is a university team project with English and Arabic (right-to-left) interfaces.

| Patient: today | Weekly report | Health records |
| --- | --- | --- |
| <img src="docs/images/patient-home.png" width="250" alt="Today's doses"> | <img src="docs/images/patient-report.png" width="250" alt="Weekly adherence report"> | <img src="docs/images/patient-health.png" width="250" alt="Blood sugar, blood pressure and weight"> |

| Provider: patient view | Arabic interface | Appointments |
| --- | --- | --- |
| <img src="docs/images/provider-patient.png" width="250" alt="Provider view of a patient"> | <img src="docs/images/patient-home-ar.png" width="250" alt="Arabic right-to-left home screen"> | <img src="docs/images/patient-schedule.png" width="250" alt="Upcoming appointments"> |

The screenshots are from the web build running against a local Supabase stack. Every name and reading in them is made up.

## Features

- **Patients** see today's doses, mark them taken, skipped (with a reason) or missed, record blood sugar, blood pressure and weight, and review a seven-day adherence report.
- **Providers**, once approved, link patients by their ID, create medication plans and appointments, and are alerted when a patient skips three or more doses in a day.
- **Caregivers** get read-only access after the other side accepts their link request.
- Local reminders for doses and appointments on mobile.

## Architecture

```mermaid
flowchart LR
    subgraph App[Flutter app]
        UI[Screens] --> C[Cubits] --> S[Services]
    end
    S -->|sign in| A[Supabase Auth]
    S -->|queries and RPCs| DB[(Postgres)]
    DB --- R[Row Level Security]
```

State is managed with `flutter_bloc`, navigation with `go_router`.

## Database and access rules

The repository did not include the hosted database schema. [`supabase/migrations`](supabase/migrations/20260101000000_local_schema.sql) is a **reconstruction** written from the app's queries, RPC calls and the team's [design notes](docs/design-notes/). It lets the app run locally; it is not a copy of the production schema or policies.

In that reconstruction:

- A patient sees only their own records.
- A provider sees a patient only when approved and linked, and cannot approve themselves.
- A caregiver sees nothing until the request is accepted, and can never write.

[`supabase/tests/rls_test.sql`](supabase/tests/rls_test.sql) checks these rules with 12 pgTAP assertions.

## Run it locally

Needs Flutter, Docker and the [Supabase CLI](https://supabase.com/docs/guides/local-development).

```bash
supabase start          # applies the migration
supabase test db        # runs the access-rule tests
cp .env.example .env    # then paste the publishable key printed by `supabase status`
flutter pub get
flutter run -d chrome   # or a connected device
```

Provider accounts start as `pending`. There is no admin screen, so approve one in the database:

```sql
update public.user_roles set status = 'approved' where role = 'provider' and user_id = '<id>';
```

## Limitations

- No Dart unit or widget tests yet.
- Reminders were not verified on a physical device for this publication; the web build does not exercise them.
- Not a medical device, and not for use with real patient data as it stands.

## Team

- **Nawaf Almatrafi** ([llNawaf](https://github.com/llNawaf)) — team leader and repository maintainer. Committed the application to this repository, aligned the data models with the team's UML design and, for this publication, added the local schema, access-rule tests and setup.
- **Samuel T Darblo** — team member.

The [design notes](docs/design-notes/) were written to brief an AI coding assistant on the backend. The local schema, tests and this README were prepared with AI assistance.
