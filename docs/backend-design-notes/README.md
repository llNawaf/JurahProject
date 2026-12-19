# Backend Handoff Package for Claude Code

This directory contains the complete, implementation-ready backend logic and architectural definitions for the Jurah project.

The objective of this package is to guide AI assistants (specifically Claude Code) in generating the necessary backend logic, schemas, and API controllers precisely matched to the current Flutter frontend state, zeroing out over-engineering and scope creep.

## Included Documentation Files

1. `01_app_logic_overview.md` - Core scope limitations and app boundaries.
2. `02_roles_and_permissions.md` - Access privileges across Patient, Provider, and Caregiver roles.
3. `03_security_and_validation.md` - Rules ensuring strict separation and valid logic workflows.
4. `04_feature_logic_structure.md` - The algorithmic behaviors of the specific allowed features.
5. `05_data_models.md` - The absolute minimum necessary entity/schema definitions.
6. `06_weekly_summary_logic.md` - The specific computational rules for the Provider/Patient 7-day summary view.
7. `07_health_logic.md` - The strict boundary limiting health data to Blood Sugar and Weight.
8. `08_implementation_order.md` - The chronological plan Claude should follow when building the logic.
9. `09_frontend_integration.md` - What the existing Flutter App strictly expects from the backend.
10. `10_assumptions_and_boundaries.md` - Clarifications of what is explicitly banned or ignored.

**Instructions for Claude Code**: Read these documents sequentially before beginning implementation. Treat the boundaries defined herein as absolute laws. Do not implement features not defined in these files.
