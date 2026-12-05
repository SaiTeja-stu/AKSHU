# AKSHU — Autonomous AI Companion & Student Productivity App

**AKSHU** is a Flutter-based Android AI assistant and productivity application designed with a clean, minimal enterprise UI (Obsidian Dark & Crisp Slate Light themes, smooth transitions, and interactive 3D components).

---

## ✨ Key Features

- **Multi-Lingual AI Voice & Chat Assistant**
  - Supports **Telugu, English, Hindi, and Tamil** with strict language mirroring (`SpeechService` + `VoiceCommandService`).
  - Hybrid AI routing: Local PC **OpenJarvis** (`llama3.2:latest`) with seamless cloud fallback to **Google Gemini**.
  - Voice synthesis via **ElevenLabs** + offline `flutter_tts` fallback.
  - Native Android `ACTION_ASSIST` / `ACTION_VOICE_COMMAND` digital assistant integration.
- **Resume-Matched Latest Internships & Auto-Apply**
  - Upload your `.pdf` or `.txt` resume — extracts **Full Name, Email, Phone, Batch, Skills, GitHub, and LinkedIn** via Gemini multimodal PDF parsing.
  - Fetches live internships from **Remotive**, **Arbeitnow**, and **Unstop**, strictly filtered for **India** or **outside-India roles with Visa + Relocation/Accommodation**.
  - Ranks results by **% Skill Match** and **Latest Posted Date**, with 1-tap AI pitch generation, clipboard packet copy, and direct **Internshala, Naukri, Unstop, and LinkedIn** portal launching.
- **Productivity & Study Workspace**
  - **Expense Tracker:** SQLite-backed daily spend logging via voice or manual entry.
  - **Speaking Challenge Alarm:** Wake-up alarm with impromptu speaking topic practice.
  - **Exam Notes & PDFs:** Aptitude & CS core preparation hub.
  - **Tamil Learning:** Daily vocabulary and AI-evaluated quizzes.
  - **Peer Messages & Stealth Disguise Mode:** Built-in calculator/app disguise launcher.
- **Public API Integrations (`PublicApisService`)**
  - Live **Weather** (`Open-Meteo`), **Dictionary** (`Free Dictionary API`), **Books** (`Open Library`), and **Jobs/Internships** (`Remotive`, `Arbeitnow`, `Unstop`).

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter (Dart `^3.11.1`), Material 3 |
| **Native Android** | Kotlin (`MainActivity.kt`), `MethodChannel`s for app launching, URLs & system assistant |
| **AI & Voice** | Google Gemini API, Local OpenJarvis, ElevenLabs TTS, `speech_to_text`, `flutter_tts` |
| **Local Storage** | `sqflite`, `shared_preferences` |
| **Public APIs** | Remotive, Arbeitnow, Unstop, Open-Meteo, Free Dictionary, Open Library |

---

## 📁 Project Structure

```text
lib/
├── config/
│   └── constants.dart
├── models/
│   ├── chat_message.dart
│   ├── expense_item.dart
│   ├── peer_chat.dart
│   └── tamil_word.dart
├── screens/
│   ├── splash_onboarding_screen.dart
│   ├── main_dock_screen.dart
│   ├── home_screen.dart
│   ├── internships_screen.dart
│   ├── live_voice_screen.dart
│   ├── ai_chat_screen.dart
│   ├── expense_screen.dart
│   ├── alarm_screen.dart
│   ├── exam_pdfs_screen.dart
│   ├── tamil_learning_screen.dart
│   ├── chat_list_screen.dart
│   ├── chat_conversation_screen.dart
│   └── disguise_screen.dart
├── services/
│   ├── gemini_service.dart
│   ├── speech_service.dart
│   ├── voice_command_service.dart
│   ├── public_apis_service.dart
│   ├── internship_auto_apply_service.dart
│   ├── expense_service.dart
│   ├── alarm_service.dart
│   ├── chat_service.dart
│   ├── disguise_service.dart
│   └── system_service.dart
├── theme/
│   └── akshu_theme.dart
└── widgets/
    ├── mnc_ui.dart
    ├── bento_card.dart
    ├── assistant_popup.dart
    └── glowing_orb.dart
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (`>= 3.11.1`)
- Android SDK (API 24+)

### Setup & Run
```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis & tests
flutter analyze
flutter test

# 3. Build release APK
flutter build apk --release
```

> **Note:** Configure your own API keys in `lib/config/constants.dart` before building, and keep private keys out of public repositories.
