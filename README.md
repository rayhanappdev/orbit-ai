# ORBIT — AI Voice Assistant

Futuristic HUD-style personal AI assistant built with Flutter.
Tap the glowing core and talk, or type — in English or Bangla.

## Features
- Animated HUD core (rotating rings, state colours: listening/thinking/speaking)
- Real voice input (Android SpeechRecognizer) + voice replies (Android TTS, Bengali/English)
- Commands: time, date, Dhaka weather (Open-Meteo, no API key), open
  YouTube/Facebook/Google/WhatsApp/Maps/Shekhai/GitHub/Instagram,
  Google search, reminders/notes (saved on device), calculator, jokes, help
- Bengali (script + romanised) and English command parsing
- Chat history saved locally, reminder manager, settings
  (voice replies on/off, Bangla/English voice input)

## Tech
Flutter, Provider, http,
native Kotlin platform channel for speech (no extra plugins).

## Run
```bash
flutter pub get
flutter run
```

Author: Md Rabbi Rayhan
