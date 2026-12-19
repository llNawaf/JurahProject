# App Logic Overview

## Core Scope
This document outlines the strict logic scope for the Jurah application backend. The backend must strictly mirror the current real app implementation without over-engineering or adding non-existent future features.

## Application Purpose
The application supports a tripartite system managing interactions between:
1. **Patients**
2. **Healthcare Providers**
3. **Caregivers** *(Note: A separate caregiver role is not required; any patient account can act as a caregiver for another patient based on approved links).*

## Defined Logic Scope
The backend architecture covers only the following operational flows:
- **Authentication & Identity**: Supporting basic registration, login, and Role-Based Access Control using the identified three roles.
- **Medication Adherence**: Tracking medication plans, generating daily doses, and recording their statuses (Taken, Skipped, Missed).
- **Health Tracking**: Restricted entirely to two metrics: **Blood Sugar** and **Weight**.
- **Appointments**: Core appointment scheduling between Providers and Patients.
- **Adherence Reporting**: Generation of 'Weekly Summaries' for providers to review patient compliance.
- **Caregiver Linking**: A lightweight ID-based request and approval system linking a caregiver to a patient for read-only monitoring without complex navigation.

## Guiding Principles for Implementation
- **Do not invent extra features**: Stay strictly within the bounds defined in the package.
- **Maintain simplicity**: The Caregiver flow and Health tracking modules are intentionally simple right now.
- **Focus on API endpoints**: Build out the discrete endpoints required to serve the existing Flutter UI flows.
