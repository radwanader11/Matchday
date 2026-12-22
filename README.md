# MatchDay ⚽

A Flutter app for football fans: matches, league standings, favorite teams, profile and chat.

## Features
- Sign up, log in and password reset (Firebase Authentication)
- Matches and standings from football-data.org, with loading/error states and a local cache for offline use
- Favorite teams and profile picture
- One-to-one chat with text and images (Cloud Firestore, Firebase Storage)
- Push notifications on web (Firebase Cloud Messaging)
- Video call by opening Google Meet

## Tech stack
Flutter, Provider, Firebase, `http`, `shared_preferences`, Node.js + Express backend

## Run
Backend (holds the API keys):

    cd backend
    npm install
    cp .env.example .env      # fill in your keys
    # add your Firebase service account key file (never commit it);
    # its name must match the one loaded in firebase-admin.js
    node server.js

Storage emulator (used for images):

    firebase emulators:start --only storage

App:

    flutter pub get
    flutter run -d chrome

## Structure
    lib/models      data models
    lib/services    API, auth, chat, storage, notifications
    lib/providers   state management
    lib/screens     UI
    backend/        Express server

## Known limitations
- The backend and Storage emulator addresses are local (`localhost`), so the app is meant to run on the development machine.
- The home tab shows sample match data.
