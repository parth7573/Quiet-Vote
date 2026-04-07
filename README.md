# QuietVote - Anonymous Polling App

An elegant, real-time anonymous polling application built with Flutter and Firebase.

## Features

✅ **Anonymous Voting** - Complete privacy, no one knows who voted for what  
✅ **Real-time Updates** - See results update live with Firebase Firestore  
✅ **6-Digit Poll Codes** - Easy sharing via WhatsApp, Telegram, SMS  
✅ **Vote Threshold** - Results appear only after minimum votes  
✅ **Poll Management** - Creators can manage participants and votes  
✅ **Dark/Light Theme** - Switch between themes  
✅ **Poll Categories** - Personal, Work, Friends, Public  
✅ **Scheduled Polls** - Set future start times  
✅ **Export Results** - Download as PDF or image  
✅ **Vote Edit Window** - Change vote within 5 minutes  
✅ **Poll Analytics** - Detailed insights for creators  

## Tech Stack

- **Framework**: Flutter 3.x
- **Backend**: Firebase (Auth, Firestore)
- **State Management**: Provider
- **UI**: Material Design 3

## Prerequisites

Before you begin, ensure you have:
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Firebase account
- Git

## Installation

### 1. Install Flutter

**Windows:**
```bash
# Download Flutter SDK from https://docs.flutter.dev/get-started/install/windows
# Extract to C:\src\flutter
# Add to PATH: C:\src\flutter\bin
flutter doctor
```

**macOS/Linux:**
```bash
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"
flutter doctor
```

### 2. Clone & Setup Project

```bash
cd c:\Users\ASUS\Desktop\Project\quietvote
flutter pub get
```

### 3. Firebase Setup

#### A. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project" → Name it "QuietVote"
3. Enable Google Analytics (optional)
4. Click "Create Project"

#### B. Enable Authentication

1. In Firebase Console → **Authentication** → **Get Started**
2. Click **Sign-in method** tab
3. Enable **Email/Password**
4. Save

#### C. Create Firestore Database

1. In Firebase Console → **Firestore Database** → **Create database**
2. Choose **Start in test mode** (we'll add rules later)
3. Select location closest to your users
4. Click **Enable**

#### D. Add Firestore Security Rules

Go to **Firestore Database** → **Rules** tab and paste:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Polls collection
    match /polls/{pollId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        request.auth.uid == resource.data.creatorId;
    }
    
    // Votes subcollection
    match /polls/{pollId}/votes/{voteId} {
      allow read: if request.auth != null && 
        request.auth.uid == get(/databases/$(database)/documents/polls/$(pollId)).data.creatorId;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

#### E. Register Your App

**For Android:**

1. In Firebase Console → **Project Settings** → Add Android app
2. Package name: `com.example.quietvote`
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json`

**For iOS:**

1. In Firebase Console → **Project Settings** → Add iOS app
2. Bundle ID: `com.example.quietvote`
3. Download `GoogleService-Info.plist`
4. Place it in: `ios/Runner/GoogleService-Info.plist`

#### F. Configure Android

Edit `android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

Edit `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'

android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

### 4. Run the App

```bash
# Check connected devices
flutter devices

# Run on connected device
flutter run

# Run in release mode
flutter run --release
```

## Project Structure

```
quietvote/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── user_model.dart
│   │   ├── poll_model.dart
│   │   └── vote_model.dart
│   ├── screens/                  # UI screens
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   ├── register_screen.dart
│   │   │   └── forgot_password_screen.dart
│   │   ├── polls/
│   │   │   ├── home_screen.dart
│   │   │   ├── create_poll_screen.dart
│   │   │   ├── join_poll_screen.dart
│   │   │   ├── vote_screen.dart
│   │   │   ├── poll_results_screen.dart
│   │   │   ├── poll_details_screen.dart
│   │   │   └── my_polls_screen.dart
│   │   └── profile_screen.dart
│   ├── services/                 # Business logic
│   │   ├── auth_service.dart
│   │   ├── firestore_service.dart
│   │   └── poll_code_service.dart
│   ├── providers/                # State management
│   │   ├── auth_provider.dart
│   │   ├── poll_provider.dart
│   │   └── theme_provider.dart
│   ├── widgets/                  # Reusable widgets
│   │   ├── custom_button.dart
│   │   ├── custom_text_field.dart
│   │   └── poll_card.dart
│   └── utils/                    # Constants & helpers
│       ├── constants.dart
│       ├── theme.dart
│       └── validators.dart
├── assets/                       # Images, fonts
├── pubspec.yaml                  # Dependencies
└── README.md
```

## Usage Guide

### Creating a Poll

1. Tap **+ FAB** button on home screen
2. Enter poll question
3. Add 2-10 options
4. Set expiry date/time
5. Configure settings (threshold, multiple votes, etc.)
6. Tap **Create Poll**
7. Share the 6-digit code

### Joining a Poll

1. Tap **Join Poll** button
2. Enter 6-digit poll code
3. Tap **Join**
4. Vote for your choice
5. See results (after threshold met)

### Managing Polls (Creator)

1. Go to **My Polls** tab
2. Tap on a poll
3. View voters list (names + IDs)
4. Remove unauthorized votes
5. Close or delete poll
6. Export results as PDF

## Color Scheme

- **Primary**: Deep Purple (#673AB7)
- **Secondary**: Teal (#009688)
- **Accent**: Amber (#FFC107)
- **Error**: Red (#F44336)
- **Success**: Green (#4CAF50)

## Firebase Collections Structure

### Users Collection
```json
{
  "userId": "auto-generated",
  "name": "John Doe",
  "email": "john@example.com",
  "createdAt": "timestamp"
}
```

### Polls Collection
```json
{
  "pollId": "auto-generated",
  "pollCode": "ABC123",
  "creatorId": "user-id",
  "title": "What's your favorite color?",
  "options": ["Red", "Blue", "Green"],
  "maxVotes": 100,
  "expiryDateTime": "timestamp",
  "voteThreshold": 2,
  "allowMultipleVotes": false,
  "createdAt": "timestamp",
  "status": "active",
  "category": "Personal",
  "voters": ["userId1", "userId2"],
  "votes": {
    "0": 5,
    "1": 3,
    "2": 7
  }
}
```

## Troubleshooting

### Firebase Connection Issues
```bash
flutter clean
flutter pub get
flutter run
```

### Build Errors
- Check `minSdkVersion` is 21 or higher
- Ensure `google-services.json` is in correct location
- Run `flutter doctor` to check setup

### Hot Reload Not Working
- Restart the app
- Check for syntax errors
- Try `r` (hot reload) or `R` (hot restart)

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature-name`
3. Commit changes: `git commit -m 'Add feature'`
4. Push to branch: `git push origin feature-name`
5. Submit pull request

## License

This project is licensed under the MIT License.

## Support

For issues or questions:
- Create an issue on GitHub
- Email: support@quietvote.com

## Roadmap

- [ ] Add social media authentication
- [ ] Implement push notifications
- [ ] Add poll templates library
- [ ] Create web version
- [ ] Add multi-language support
- [ ] Implement poll analytics dashboard

---

**Built with ❤️ using Flutter & Firebase**
