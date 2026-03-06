# Firebase Setup Guide for RationPoints

This guide explains how to set up Firebase for the RationPoints application, including both Firebase Emulators (for development) and real Firebase services (for production).

---

## 🔧 Current Configuration

The app is currently configured to use **Firebase Emulators by default**. This is controlled by the flag in `lib/core/config/firebase_config.dart`:

```dart
static const bool useEmulator = true; // Set to false for production
```

---

## 📋 Prerequisites

1. **Node.js and npm** installed (for Firebase CLI)
2. **Firebase CLI** installed globally
3. **Google account** for Firebase Console access

---

## 🚀 Quick Setup

### Option A: Using Firebase Emulators (Recommended for Development)

**Step 1: Install Firebase CLI**
```bash
npm install -g firebase-tools
```

**Step 2: Login to Firebase**
```bash
firebase login
```

**Step 3: Initialize Firebase in the project**
```bash
cd /home/user/flutter_app
firebase init
```

Select the following options:
- **Firestore**: Rules and indexes files
- **Functions**: Cloud Functions for points calculation
- **Emulators**: Auth, Firestore, Functions

**Step 4: Start Firebase Emulators**
```bash
firebase emulators:start
```

This will start:
- **Auth Emulator**: http://localhost:9099
- **Firestore Emulator**: http://localhost:8080
- **Functions Emulator**: http://localhost:5001
- **Emulator UI**: http://localhost:4000

**Step 5: Run the Flutter app**
```bash
flutter run
```

The app will automatically connect to the emulators (configured in `firebase_config.dart`).

---

### Option B: Using Real Firebase Services (Production)

**Step 1: Create Firebase Project**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `rationpoints-prod` (or your preferred name)
4. Enable Google Analytics (optional)
5. Create project

**Step 2: Add Android App to Firebase**

1. In Firebase Console, click "Add app" → Android icon
2. Enter Android package name: `com.rationpoints.rewards`
3. Enter app nickname: `RationPoints`
4. Download `google-services.json`
5. Place it in: `android/app/google-services.json`

**Step 3: Configure FlutterFire**

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for the project
flutterfire configure
```

This will:
- Generate `lib/firebase/firebase_options.dart` with your project credentials
- Configure iOS and web platforms (if needed)

**Step 4: Enable Firebase Services**

In Firebase Console:

**Authentication:**
- Go to Build → Authentication → Sign-in method
- Enable "Phone" provider
- Configure test phone numbers for development (optional)

**Firestore Database:**
- Go to Build → Firestore Database
- Click "Create database"
- Choose "Start in production mode" (or test mode for development)
- Select location (closest to your users)

**Cloud Functions:**
- Go to Build → Functions
- Upgrade to Blaze plan (pay-as-you-go, required for functions)

**Step 5: Update firebase_config.dart**

```dart
static const bool useEmulator = false; // Switch to production
```

**Step 6: Deploy Security Rules**

```bash
firebase deploy --only firestore:rules
```

**Step 7: Run the app**

```bash
flutter run --release
```

---

## 📁 Firebase Project Structure

```
rationpoints-app/
├── firebase.json                 # Firebase configuration
├── .firebaserc                   # Firebase project aliases
├── firestore.rules               # Firestore security rules
├── firestore.indexes.json        # Firestore indexes
└── functions/                    # Cloud Functions
    ├── package.json
    ├── tsconfig.json
    └── src/
        └── index.ts              # Functions entry point
```

### Sample `firebase.json`

```json
{
  "firestore": {
    "rules": "firestore.rules",
    "indexes": "firestore.indexes.json"
  },
  "functions": [
    {
      "source": "functions",
      "codebase": "default",
      "ignore": [
        "node_modules",
        ".git",
        "firebase-debug.log",
        "firebase-debug.*.log"
      ]
    }
  ],
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "functions": {
      "port": 5001
    },
    "ui": {
      "enabled": true,
      "port": 4000
    },
    "singleProjectMode": true
  }
}
```

### Sample `.firebaserc`

```json
{
  "projects": {
    "default": "rationpoints-prod"
  }
}
```

---

## 🔥 Firestore Security Rules

**Production-ready rules** (restrict access):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isOwner(userId);
      allow create: if isAuthenticated() && request.auth.uid == userId;
      allow update: if isOwner(userId) && 
                      // Prevent tampering with points fields
                      !request.resource.data.diff(resource.data).affectedKeys().hasAny([
                        'pointsBalance'
                      ]);
    }
    
    // Products collection (read-only for users)
    match /products/{productId} {
      allow read: if isAuthenticated();
    }
    
    // Orders collection
    match /orders/{orderId} {
      allow read: if isAuthenticated() && resource.data.userId == request.auth.uid;
      allow create: if isAuthenticated() && request.resource.data.userId == request.auth.uid;
    }
    
    // PointsTransactions collection (read-only for users, write via Cloud Functions)
    match /pointsTransactions/{txId} {
      allow read: if isAuthenticated() && resource.data.userId == request.auth.uid;
    }
    
    // Redemptions collection
    match /redemptions/{redemptionId} {
      allow read, create: if isAuthenticated() && resource.data.userId == request.auth.uid;
    }
    
    // Config collection (read-only)
    match /config/{docId} {
      allow read: if isAuthenticated();
    }
  }
}
```

---

## 🧪 Testing with Emulators

### Advantages of Firebase Emulators:
- ✅ **Free**: No cloud costs during development
- ✅ **Fast**: Local testing without network latency
- ✅ **Offline**: Work without internet connection
- ✅ **Reset**: Clear all data instantly for testing
- ✅ **Debugging**: Easier to debug with local logs

### Emulator UI Features:
- View and edit Firestore data
- Trigger Cloud Functions manually
- View authentication users
- Monitor emulator logs

Access at: http://localhost:4000

---

## 🔄 Switching Between Emulators and Production

**1. Update `lib/core/config/firebase_config.dart`:**

```dart
// For development (emulators)
static const bool useEmulator = true;

// For production (real Firebase)
static const bool useEmulator = false;
```

**2. Rebuild the app:**

```bash
flutter clean
flutter pub get
flutter run
```

---

## 📊 Seed Data for Development

To populate the Firestore database with sample products (for testing):

**Using Firebase Emulator UI:**
1. Start emulators: `firebase emulators:start`
2. Open Emulator UI: http://localhost:4000
3. Go to Firestore tab
4. Create collection: `products`
5. Import the 15 sample products from `PHASE_3_STATUS.md`

**Using Firebase Console (Production):**
1. Go to Firestore Database in Firebase Console
2. Click "Start collection"
3. Collection ID: `products`
4. Add documents manually or use Firestore Import/Export

---

## 🔐 Authentication Setup

### Phone Authentication Configuration:

**1. Firebase Console:**
- Go to Authentication → Sign-in method
- Enable "Phone" provider
- No additional configuration needed for emulators

**2. Test Phone Numbers (Optional):**
For development without sending real SMS:
- Add test phone numbers in Authentication settings
- Example: +213 555 0001 → Code: 123456

### Auth Flow in App:
1. User enters phone number
2. Firebase sends OTP (SMS)
3. User enters OTP code
4. User is authenticated
5. Redirect to profile setup or home

---

## 🚨 Common Issues & Troubleshooting

### Issue: "No Firebase App '[DEFAULT]' has been created"
**Solution:** Ensure Firebase is initialized in `main.dart` before running the app.

### Issue: Emulators not connecting
**Solution:**
- Check emulator ports are not in use
- Restart emulators: `firebase emulators:start`
- Check `firebase_config.dart` has correct ports

### Issue: "DefaultFirebaseOptions" errors
**Solution:** Run `flutterfire configure` to generate `firebase_options.dart`

### Issue: Firestore permission denied
**Solution:** Check security rules allow the operation

---

## 📝 Next Steps After Setup

1. ✅ Firebase configured (emulators or production)
2. ✅ App runs without Firebase initialization errors
3. 🔄 **Phase 4**: Implement Auth flow (phone login, OTP, profile setup)
4. 🔄 **Phase 4**: Implement product catalog with Firestore
5. 🔄 **Phase 4**: Deploy Cloud Functions for points calculation

---

## 📞 Support

If you encounter issues:
- Check Firebase Console logs
- Check emulator logs
- Review `firebase-debug.log`
- Consult [Firebase Documentation](https://firebase.google.com/docs)

