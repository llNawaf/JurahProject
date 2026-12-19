# Backend design notes

The team's early specification of the backend, written before it was built and used as the brief for an AI coding assistant. It records intent, not the current system:

- it describes REST endpoints with JWT, while the app talks to Supabase directly;
- it limits health data to blood sugar and weight, while the app also records blood pressure;
- it links caregivers by invite code, while the app uses link requests.

## Documents

1. `01_app_logic_overview.md`: scope and boundaries
2. `02_roles_and_permissions.md`: patient, provider and caregiver access
3. `03_security_and_validation.md`: separation and validation rules
4. `04_feature_logic_structure.md`: feature behaviour
5. `05_data_models.md`: entities
6. `06_weekly_summary_logic.md`: the seven-day summary
7. `07_health_logic.md`: health entries
8. `08_implementation_order.md`: planned build order
9. `09_frontend_integration.md`: what the Flutter app expects
10. `10_assumptions_and_boundaries.md`: assumptions and exclusions
