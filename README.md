# 🩺 Jurah – Medication & Health Tracking App

Jurah is a mobile application designed to help patients manage their medications and health records, while allowing healthcare providers to monitor adherence and improve patient care.

🚀 Features
👤 Patient
View daily medication doses (Today screen)
Mark doses as Taken / Missed / Skipped
Track health readings:
Blood Sugar
Blood Pressure
Weight
View weekly adherence report
Receive reminders and notifications
🩺 Provider
Create and manage medication plans
View patient adherence reports
Monitor patient health data
Receive alerts for missed doses
👥 Caregiver
View patient medication schedule
Monitor adherence and health status
⚙️ Tech Stack
Language: Dart
Framework: Flutter
Backend: Supabase
Database: PostgreSQL
Authentication: Supabase Auth
Notifications: flutter_local_notifications
State Management: Bloc
🧱 Architecture
Client–Server Architecture
Flutter (Frontend) + Supabase (Backend)
MVC-inspired structure:
Models → Data layer
Services → Business logic
UI (Flutter widgets) → View
📱 Screens
Login / Register
Today (Daily doses)
My Health
Weekly Report
Appointments
Provider Dashboard
Settings
🔐 Security
User authentication required
Role-based access (Patient / Provider / Caregiver)
Secure data handling using Supabase
RLS (Row Level Security) applied
📦 Project Structure
lib/
├── core/
├── models/
├── services/
├── blocs/
├── features/
├── widgets/
└── router/
⚠️ Notes
Only patients can update dose status
Providers can only manage linked patients
Caregivers have read-only access
📌 Future Improvements
Dark mode support
Advanced analytics for adherence
AI-based health recommendations
👨‍💻 Author
Nawaf Almutrafi
Samuel T Darblo
