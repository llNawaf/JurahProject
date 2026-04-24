# 🩺 Jurah – Medication & Health Tracking App

Jurah is a mobile application developed to help patients manage their medications and health data efficiently, while enabling healthcare providers to monitor adherence and improve patient care.

---

## 🚀 Features

### 👤 Patient
- View daily medication schedule (Today screen)
- Mark doses as **Taken / Missed / Skipped**
- Track health readings:
  - Blood Sugar
  - Blood Pressure
  - Weight
- View weekly adherence report
- Receive medication reminders

### 🩺 Provider
- Create and manage medication plans
- Monitor patient adherence
- View patient health data
- Receive alerts for missed doses

### 👥 Caregiver
- View patient medication schedule
- Monitor adherence and health status (read-only)

---

## ⚙️ Tech Stack

- **Programming Language:** Dart  
- **Framework:** Flutter  
- **Backend:** Supabase  
- **Database:** PostgreSQL  
- **Authentication:** Supabase Auth  
- **Notifications:** flutter_local_notifications  
- **State Management:** Bloc  

---

## 🧱 Architecture

The application follows a **Client–Server Architecture**, where:

- The mobile app (Flutter) acts as the client  
- Supabase provides backend services (authentication, database, APIs)  

Internally, the app follows an MVC-like structure:
- **Models** → represent data  
- **Services** → handle business logic and API calls  
- **UI (Widgets)** → display data to users  

---

## 📱 Main Screens

- Login / Register  
- Today (Daily Doses)  
- My Health  
- Weekly Report  
- Appointments  
- Provider Dashboard  
- Settings  

---

## 🔐 Security

- Secure authentication using Supabase  
- Role-based access control (Patient / Provider / Caregiver)  
- Row Level Security (RLS) applied at database level  
- Each user can only access their own data or linked data  

---

## 📦 Project Structure
lib/
├── core/
├── models/
├── services/
├── blocs/
├── features/
├── widgets/
└── router/

---

## ⚠️ Important Notes

- Only patients can update dose status  
- Providers can only manage linked patients  
- Caregivers have read-only access  
- Data access is controlled via Supabase RLS  

---

## 📌 Future Improvements

- Dark mode support  
- Advanced analytics for adherence  
- Smart health recommendations  

---

## 👨‍💻 Author
Nawaf Almutrafi  
Samuel T Darblo
