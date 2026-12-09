# audio_transcriber_app

A Flutter mobile application for live and pre-recorded audio transcription and automated text summarization, connected to the Django and Django Channels backend via WebSockets and REST APIs.

## Features
- **Live Audio Transcription:** Stream real-time audio and display transcribed text immediately over WebSockets.
- **Audio File Upload:** Select and upload pre-recorded audio files to transcribe through the backend REST API.
- **Automated Summarization:** View concise summaries generated from transcribed audio content.

## Tech Stack
- **Mobile Framework:** Flutter (Dart)
- **Communication:** WebSockets & REST APIs
- **Backend Service:** Django & Django Channels

### Backend Repository
- [Audio Transcriber Backend](https://github.com/aalaa-z/audio_transcriber_backend)

## Setup & Installation

1. **Clone the repository**
git clone https://github.com/aalaa-z/audio_transcriber_app.git
cd audio_transcriber_app/frontend/audio_transcriber_app1

2. **Install dependencies**
flutter pub get

3. **Configure backend endpoint**
Update the backend API and WebSocket URLs in your Flutter app configuration to point to your running backend server (for example, `http://127.0.0.1:8000/`).

4. **Run the application**
flutter run
