# 🩺 Thrombosis Prediction System

> AI-Powered Premium Healthcare Mobile Application

## Overview

A production-ready Flutter mobile application that uses Google Gemini 2.5 Flash AI to predict thrombosis risk and provide smart medical recommendations.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| State Management | Riverpod + Flutter Hooks |
| Routing | GoRouter |
| Backend | Supabase (PostgreSQL + Auth + Storage + Realtime) |
| AI | Google Gemini 2.5 Flash API |
| Networking | Dio |
| UI | Material 3 + Glassmorphism + Custom Animations |
| Local Storage | Hive |

## Features

### 🤖 AI Features (Gemini 2.5 Flash)
- **Thrombosis Risk Explanation** - AI explains your risk level in plain language
- **Health Recommendations** - Personalized AI-generated health advice
- **AI Medical Chatbot** - Real-time chat with medical AI assistant
- **Report Summaries** - AI-generated medical report summaries
- **Health Insights** - Weekly trend analysis

### 📱 App Screens
1. Splash Screen (animated)
2. Onboarding (3 pages)
3. Login / Register / Forgot Password
4. Home Dashboard
5. Thrombosis Prediction Form (3-step wizard)
6. Prediction Results with AI explanation
7. Analytics with charts
8. Prediction History
9. AI Chatbot
10. Reports (PDF generation)
11. Reminders
12. Notifications
13. Emergency Contacts
14. Profile
15. Settings (Dark/Light, Language)

### 🎨 Design
- Glassmorphism cards
- Animated gradients
- Risk gauge animations
- Chart animations
- Hero transitions
- Dark/Light theme

## Setup

### 1. Configure Environment
Edit `.env` file:
```env
SUPABASE_URL=https://vtkgiuhtjgbduwlkwbbh.supabase.co
SUPABASE_ANON_KEY=<your-anon-key>
GEMINI_API_KEY=<your-gemini-api-key>
```

### 2. Get Gemini API Key
1. Visit [Google AI Studio](https://aistudio.google.com/)
2. Create a new API key
3. Add it to `.env`

### 3. Run Supabase Schema
Execute `supabase/schema.sql` in your Supabase SQL Editor.

### 4. Install Dependencies
```bash
flutter pub get
```

### 5. Run Application
```bash
flutter run
```

## Project Structure

```
lib/
├── core/               # Constants, errors, extensions, utils
│   ├── constants/      # Colors, text styles, app constants
│   ├── errors/         # Failure classes
│   └── extensions/     # Context, String extensions
├── config/             # App theme (dark + light)
├── shared/             # Reusable widgets
│   └── widgets/        # GlassCard, PremiumButton, etc.
├── services/           # GeminiService, SupabaseService
├── routes/             # GoRouter configuration
└── features/
    ├── splash/         # Animated splash screen
    ├── onboarding/     # 3-page onboarding
    ├── auth/           # Login, Register, Forgot Password
    ├── home/           # Dashboard
    ├── prediction/     # 3-step prediction form + results
    ├── analytics/      # Charts and trends
    ├── history/        # Prediction history
    ├── chatbot/        # AI chat with Gemini
    ├── reports/        # PDF reports
    ├── reminders/      # Medication reminders
    ├── notifications/  # Push notifications
    ├── profile/        # User profile
    ├── settings/       # App settings
    └── emergency/      # Emergency contacts & SOS
```

## Supabase Tables

- `users` - User profiles
- `medical_profiles` - Medical history
- `thrombosis_predictions` - All risk predictions
- `health_logs` - Daily health tracking
- `reminders` - User reminders
- `reports` - Generated reports
- `chatbot_messages` - Chat history
- `notifications` - Push notifications
- `emergency_contacts` - SOS contacts

## Thrombosis Risk Algorithm

The risk score (0-100%) is calculated from:
- Age factor (up to 25 points)
- BMI (up to 15 points)
- Smoking status (up to 20 points)
- Medical conditions: diabetes, hypertension, heart disease
- Previous thrombosis history (+30 points)
- Lab values: D-Dimer, cholesterol, SpO2, heart rate

Risk Levels:
- 🟢 **Low** (0-29%)
- 🟡 **Moderate** (30-49%)
- 🟠 **High** (50-69%)
- 🔴 **Critical** (70-100%)

## Graduation Presentation Notes

This application demonstrates:
1. **Clean Architecture** with feature-based organization
2. **AI Integration** without backend (direct Gemini API)
3. **Real-time Database** with Supabase
4. **Premium UI/UX** with animations
5. **Medical Domain Knowledge** in risk algorithm
6. **Production Readiness** with error handling, offline support

---
Built with ❤️ for Graduation Project 2025
