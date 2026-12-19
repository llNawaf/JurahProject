# Health Logic

The health tracking functional scope is strictly and intentionally restricted to two metrics. Do not add architecture or generic tables for extra health metrics (like Heart Rate, Blood Pressure, etc.) into the data model at this stage.

## 1. Blood Sugar
- **Data Points Collected**:
  - `value`: (Float) The actual reading.
  - `unit`: (String) e.g., 'mg/dL' or 'mmol/L'.
  - `timestamp`: The exact time of the reading.
  - `next_measurement`: (DateTime, Optional) A scheduled reminder time for the next check.
  - `notes`: (Text, Optional) Context for the reading (e.g., 'Post-meal', 'Fasting').
- **Retrieval**: Stored as a time-series history for the patient to view and the provider to monitor.

## 2. Weight
- **Data Points Collected**:
  - `value`: (Float) Current weight.
  - `unit`: (String) e.g., 'kg' or 'lbs'.
  - `target_weight`: (Float, Optional) The patient's goal weight.
  - `timestamp`: The exact time of the reading.
  - `next_measurement`: (DateTime, Optional) A scheduled reminder time for the next weigh-in.
  - `notes`: (Text, Optional) Context for the reading.
- **Retrieval**: Displayed as a historical series to track progress against the `target_weight`.

## Rules
- Only the `Patient` role can create, edit, or delete these records.
- The `Healthcare Provider` and `Caregiver` roles have strictly read-only access to this data.
