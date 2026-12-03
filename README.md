# NutriVision 🥗

NutriVision is an AI-powered nutrition and wellness mobile application
that helps users manage their diet and make healthier food choices.

## Features

- 🍽️ Meal description and nutrition analysis
- 🤖 AI-powered nutrition recommendations
- 🥗 Healthy meal alternatives
- 🔍 Healthy snack alternatives
- 📊 Nutrition history and statistics
- ☁️ Real-time meal synchronization
- 🔐 Secure user authentication

## Technologies

- Flutter & Dart
- Dio
- Firebase / Cloud Firestore
- REST APIs
- AI / Prompt Engineering
- BLoC / Cubit
- Unit Testing
- Widget Testing

## Architecture

The project follows a clean and scalable architecture to make
collaboration easier and keep the code maintainable.

## Team

NutriVision is developed collaboratively by a team of six developers.

## Gemini AI Assistant (local development)

Create a Gemini API key in [Google AI Studio](https://aistudio.google.com/docs/api-key), then create the git-ignored `env.json` file in the project root:

```json
{
  "GEMINI_API_KEY": "YOUR_GEMINI_API_KEY",
  "GEMINI_MODEL": "gemini-3.1-flash-lite"
}
```

Paste your API key in `env.json`; it is excluded from Git. In VS Code, select the `NutriVision` launch configuration and press F5 to run without entering the key again. Change `GEMINI_MODEL` in this file to configure the model. The API key is
never stored in Dart source. A key passed to a mobile app is still recoverable
from its binary or network traffic, so this direct integration is for local
development and testing only. Production deployments should call Gemini
through an authenticated backend proxy that stores and restricts the key
server-side. This Gemini Developer API key is separate from the Firebase API
key.


## Infographic

<img width="1672" height="941" alt="NutriVision_ Smart Nutrition App Infographic" src="https://github.com/user-attachments/assets/4650a9f1-6298-4d6d-befb-62ecf7dc03af" />
