# QuietVote - Firebase Setup Guide

This guide will help you set up Firebase for the QuietVote app.

## Prerequisites

- Firebase account (https://firebase.google.com/)
- Flutter SDK installed
- Android Studio / VS Code

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add Project" or "Create a project"
3. Enter project name: **QuietVote**
4. (Optional) Enable Google Analytics
5. Click "Create Project"
6. Wait for project to be created

## Step 2: Enable Firebase Authentication

1. In your Firebase project, click **Authentication** in the left sidebar
2. Click **Get Started**
3. Click on **Sign-in method** tab
4. Click on **Email/Password**
5. Enable the **Email/Password** toggle
6. Click **Save**

## Step 3: Create Firestore Database

1. Click **Firestore Database** in the left sidebar
2. Click **Create database**
3. Select **Start in test mode** (we'll add security rules later)
4. Choose a location (select closest to your target users)
5. Click **Enable**

## Step 4: Add Security Rules

After creating the database, add these security rules:

1. Go to **Firestore Database** → **Rules** tab
2. Replace the existing rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to check if user owns the resource
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      // Anyone authenticated can read user profiles
      allow read: if isAuthenticated();
      // Users can only write their own profile
      allow write: if isOwner(userId);
    }
    
    // Polls collection
    match /polls/{pollId} {
      // Anyone authenticated can read polls
      allow read: if isAuthenticated();
      // Anyone authenticated can create a poll
      allow create: if isAuthenticated();
      // Only poll creator can update or delete
      allow update, delete: if isAuthenticated() && 
        request.auth.uid == resource.data.creatorId;
      
      // Votes subcollection
      match /votes/{voteId} {
        // Only poll creator can read votes (to see who voted)
        allow read: if isAuthenticated() && 
          request.auth.uid == get(/databases/$(database)/documents/polls/$(pollId)).data.creatorId;
        // Anyone authenticated can create a vote
        allow create: if isAuthenticated();
        // Only the voter can update or delete their vote
        allow update, delete: if isAuthenticated() && 
          request.auth.uid == resource.data.userId;
      }
    }
  }
}
```

3. Click **Publish**

## Step 5: Register Your Android App

1. In Firebase Console, click the **gear icon** → **Project settings**
2. Scroll down and click **Add app** → Select **Android**
3. Enter the following details:
   - **Android package name**: `com.example.quietvote`
   - **App nickname**: QuietVote (optional)
   - **Debug signing certificate** (optional for now)
4. Click **Register app**
5. **Download** `google-services.json`
6. Place the file in: `android/app/google-services.json`

### Configure Android Project

1. Open `android/build.gradle` and add:

```gradle
buildscript {
    dependencies {
        // Add this line
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

2. Open `android/app/build.gradle`:

At the top, add:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Update `android` block:
```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.example.quietvote"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
}
```

## Step 6: Register Your iOS App (Optional)

1. In Firebase Console → **Project settings**
2. Click **Add app** → Select **iOS**
3. Enter the following details:
   - **iOS bundle ID**: `com.example.quietvote`
   - **App nickname**: QuietVote (optional)
4. Click **Register app**
5. **Download** `GoogleService-Info.plist`
6. Open `ios/Runner.xcworkspace` in Xcode
7. Drag `GoogleService-Info.plist` into the **Runner** folder in Xcode
8. Make sure "Copy items if needed" is checked

## Step 7: Install Dependencies

Run in your project directory:

```bash
flutter pub get
```

## Step 8: Test Firebase Connection

1. Run the app:
```bash
flutter run
```

2. Try creating an account:
   - Go to Register screen
   - Enter name, email, password
   - Click "Create Account"

3. Check Firebase Console:
   - Go to **Authentication** → **Users** tab
   - You should see the new user

4. Try creating a poll:
   - Create a poll in the app
   - Go to **Firestore Database** → **polls** collection
   - You should see the poll document

## Troubleshooting

### Android Build Errors

**Error: "google-services.json not found"**
- Make sure `google-services.json` is in `android/app/` directory
- Run `flutter clean` and `flutter pub get`

**Error: "Minimum SDK version"**
- Ensure `minSdkVersion` is 21 or higher in `android/app/build.gradle`

**Error: "Duplicate class"**
- Run: `cd android && ./gradlew clean` then `cd ..` and `flutter run`

### iOS Build Errors

**Error: "GoogleService-Info.plist not found"**
- Make sure the file is added to Xcode project
- Check "Copy Bundle Resources" in Build Phases

### Firebase Connection Issues

**Can't connect to Firebase**
- Check internet connection
- Verify `google-services.json` / `GoogleService-Info.plist` are correctly placed
- Run `flutter clean` and rebuild

**Authentication not working**
- Verify Email/Password is enabled in Firebase Console
- Check security rules allow creation

**Firestore permission denied**
- Check security rules in Firebase Console
- Make sure user is authenticated before accessing Firestore

## Production Checklist

Before deploying to production:

- [ ] Update Firestore security rules (change from test mode)
- [ ] Enable **App Check** for additional security
- [ ] Set up **Firebase Performance Monitoring**
- [ ] Configure **Crashlytics** for error reporting
- [ ] Set up **Cloud Functions** for complex operations
- [ ] Configure **Firebase Analytics**
- [ ] Add proper **error handling** and **logging**
- [ ] Test on multiple devices and OS versions
- [ ] Set up **CI/CD pipeline**

## Additional Resources

- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase YouTube Channel](https://www.youtube.com/user/Firebase)
- [Stack Overflow - Firebase](https://stackoverflow.com/questions/tagged/firebase)

## Support

If you encounter issues:
1. Check the [FlutterFire documentation](https://firebase.flutter.dev/)
2. Search [Stack Overflow](https://stackoverflow.com/questions/tagged/flutter+firebase)
3. Check [Firebase Status Page](https://status.firebase.google.com/)

---

**Congratulations! Your Firebase setup is complete!** 🎉

You can now run the QuietVote app and start creating polls!
