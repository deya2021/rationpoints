# 🚀 Production Deployment Guide - RationPoints

## Overview
This guide provides step-by-step instructions for deploying RationPoints to production.

---

## Prerequisites

### Required Tools
- ✅ Flutter SDK 3.35.4+
- ✅ Firebase CLI (`npm install -g firebase-tools`)
- ✅ Node.js 18+ (for Cloud Functions)
- ✅ Git (for version control)

### Required Accounts
- ✅ Firebase Project (Blaze Plan for Cloud Functions)
- ✅ Google Play Console account (for Android APK distribution)

---

## 🔧 Step 1: Environment Configuration

### 1.1 Firebase Project Setup

```bash
# Login to Firebase
firebase login

# Initialize Firebase in project
cd /path/to/flutter_app
firebase init

# Select:
# - Firestore (configure rules)
# - Functions (deploy Cloud Functions)
# - Hosting (optional, for web deployment)
```

### 1.2 Production Firebase Options

**IMPORTANT**: Generate production `firebase_options.dart`:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Generate firebase_options.dart for production
flutterfire configure --project=YOUR_PRODUCTION_PROJECT_ID

# This will create/update:
# - lib/firebase/firebase_options.dart
# - android/app/google-services.json
# - ios/Runner/GoogleService-Info.plist (if using iOS)
```

### 1.3 Environment Variables

Create `.env.production` file:

```env
FIREBASE_PROJECT_ID=your-production-project-id
FIREBASE_API_KEY=your-production-api-key
FIREBASE_APP_ID=your-production-app-id
FIREBASE_MESSAGING_SENDER_ID=your-production-sender-id
```

---

## 🔐 Step 2: Security Hardening

### 2.1 Deploy Production Firestore Rules

```bash
# Review production rules
cat firestore_production.rules

# Deploy to Firebase
firebase deploy --only firestore:rules

# Verify deployment
firebase firestore:indexes
```

### 2.2 Update Admin Whitelist

**CRITICAL**: Update `firestore_production.rules` with actual admin UIDs:

```javascript
function isVerifiedAdmin() {
  let adminWhitelist = [
    'REPLACE_WITH_ACTUAL_ADMIN_UID_1',
    'REPLACE_WITH_ACTUAL_ADMIN_UID_2',
  ];
  return isAdmin() && request.auth.uid in adminWhitelist;
}
```

### 2.3 Set Firestore Database Security

In Firebase Console → Firestore Database → Rules:
1. Deploy production rules
2. Test rules with Rules Playground
3. Monitor security violations in Firebase Console

---

## 🛠️ Step 3: Cloud Functions Deployment

### 3.1 Replace Production Functions

```bash
cd functions

# Backup current functions
cp index.js index.js.backup

# Replace with hardened version
cp ../index_hardened.js index.js

# Install dependencies
npm install

# Test locally (optional)
firebase emulators:start --only functions

# Deploy to production
firebase deploy --only functions

# Verify deployment
firebase functions:log
```

### 3.2 Configure Function Environment

```bash
# Set environment variables (if needed)
firebase functions:config:set app.environment="production"

# Set configuration limits
firebase functions:config:set limits.max_points_per_order=100000
firebase functions:config:set limits.max_redemption=1000000
firebase functions:config:set limits.max_bonus_points=50000
```

### 3.3 Monitor Function Logs

```bash
# View real-time logs
firebase functions:log --only onOrderCreated,awardBonusPoints

# Filter by severity
firebase functions:log --only onOrderCreated --severity ERROR
```

---

## 📱 Step 4: Flutter App Build

### 4.1 Update App Version

Edit `pubspec.yaml`:

```yaml
version: 1.0.0+1  # Format: MAJOR.MINOR.PATCH+BUILD_NUMBER
```

### 4.2 Production Build Configuration

Create `android/app/build.gradle` signing configuration:

```gradle
android {
    ...
    
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

### 4.3 Build Production APK

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release --dart-define=ENVIRONMENT=production

# Output: build/app/outputs/flutter-apk/app-release.apk
```

### 4.4 Build App Bundle (AAB) for Play Store

```bash
# Build App Bundle
flutter build appbundle --release --dart-define=ENVIRONMENT=production

# Output: build/app/outputs/bundle/release/app-release.aab
```

### 4.5 Build Web (Optional)

```bash
# Build for web deployment
flutter build web --release \
  --dart-define=ENVIRONMENT=production \
  --dart-define=flutter.inspector.structuredErrors=false

# Output: build/web/
```

---

## 🔍 Step 5: Pre-Deployment Testing

### 5.1 QA Checklist

Run through complete QA checklist (see `PRODUCTION_RELEASE_CHECKLIST.md`):

- [ ] Authentication flow (phone verification)
- [ ] User registration and profile creation
- [ ] Product browsing and search
- [ ] Cart operations (add, update, remove, clear)
- [ ] Checkout and order placement
- [ ] Order status updates (admin)
- [ ] Points calculation and balance updates
- [ ] Points redemption flow
- [ ] Transaction history
- [ ] Admin dashboard access control
- [ ] Admin product CRUD operations
- [ ] Admin order monitoring
- [ ] Admin user management
- [ ] Admin bonus points awarding
- [ ] Admin analytics and reporting
- [ ] Error handling and user feedback
- [ ] Localization (AR/FR/EN switching)
- [ ] Offline behavior
- [ ] Performance under load

### 5.2 Security Testing

- [ ] Unauthorized access attempts (non-admin accessing admin features)
- [ ] Price manipulation attempts
- [ ] Points balance manipulation attempts
- [ ] SQL injection attempts (via Firestore queries)
- [ ] Rate limiting effectiveness
- [ ] Session timeout behavior
- [ ] Data validation bypass attempts

### 5.3 Performance Testing

```bash
# Run Flutter performance profiling
flutter run --profile

# Check app size
flutter build apk --analyze-size

# Check web performance
lighthouse build/web/index.html --view
```

---

## 📦 Step 6: Production Deployment

### 6.1 Deploy Firestore Rules

```bash
firebase deploy --only firestore:rules
```

### 6.2 Deploy Cloud Functions

```bash
firebase deploy --only functions
```

### 6.3 Deploy Web App (Optional)

```bash
# Deploy to Firebase Hosting
firebase deploy --only hosting

# Or deploy to custom server
rsync -avz build/web/ user@your-server.com:/var/www/rationpoints/
```

### 6.4 Publish Android App

#### Google Play Console:
1. Create new release in Internal Testing
2. Upload `app-release.aab`
3. Add release notes
4. Submit for review
5. Once approved, promote to Production

#### Direct APK Distribution:
1. Upload `app-release.apk` to secure download server
2. Provide download link to users
3. Users must enable "Install from Unknown Sources"

---

## 📊 Step 7: Post-Deployment Monitoring

### 7.1 Firebase Console Monitoring

Monitor in real-time:
- **Firestore Usage**: Database reads/writes
- **Authentication**: New signups, active users
- **Cloud Functions**: Invocations, errors, latency
- **Crashlytics**: App crashes and errors
- **Performance Monitoring**: App startup time, network requests

### 7.2 Error Log Monitoring

Check admin error logs:
```bash
# Query error logs
firebase firestore:get error_logs --limit 50 --order-by timestamp desc

# Query business errors
firebase firestore:get business_error_logs --limit 50 --order-by timestamp desc

# Query Cloud Function errors
firebase firestore:get cloud_function_errors --limit 50 --order-by timestamp desc
```

### 7.3 Analytics Monitoring

- Monitor KPIs in Admin Analytics Dashboard
- Track user engagement metrics
- Monitor order completion rates
- Track points redemption patterns
- Monitor revenue trends

---

## 🔄 Step 8: Rollback Procedures

### 8.1 Rollback Firestore Rules

```bash
# View previous rules versions
firebase firestore:releases

# Rollback to previous version
firebase firestore:releases rollback
```

### 8.2 Rollback Cloud Functions

```bash
# List function versions
firebase functions:list

# Delete problematic function version
firebase functions:delete functionName

# Redeploy previous version
git checkout PREVIOUS_COMMIT
firebase deploy --only functions:functionName
```

### 8.3 Rollback Mobile App

- Publish previous APK/AAB version to Play Store
- Communicate rollback to users via push notification

---

## 📝 Step 9: Documentation

### Required Documentation
- ✅ `PRODUCTION_RELEASE_CHECKLIST.md` - Comprehensive QA checklist
- ✅ `SECURITY_REVIEW_REPORT.md` - Security audit findings
- ✅ `PERFORMANCE_OPTIMIZATIONS_SUMMARY.md` - Performance improvements
- ✅ `API_DOCUMENTATION.md` - Cloud Functions API reference
- ✅ `ADMIN_USER_GUIDE.md` - Admin dashboard user guide

---

## ⚠️ Important Production Considerations

### 1. Admin Account Security
- Use strong, unique passwords
- Enable 2FA for admin Firebase accounts
- Regularly rotate admin credentials
- Monitor admin activity logs

### 2. Backup Strategy
- Enable Firestore automatic backups
- Export user data regularly
- Maintain backups of Firebase configuration
- Document recovery procedures

### 3. Compliance
- GDPR compliance (if serving EU users)
- Data retention policies
- Privacy policy and terms of service
- User data deletion requests handling

### 4. Scaling Considerations
- Monitor Firestore read/write limits
- Optimize expensive queries
- Implement caching strategies
- Consider CDN for static assets

### 5. Support
- Set up customer support channels
- Create FAQ documentation
- Monitor user feedback
- Establish bug reporting process

---

## 🆘 Emergency Contacts

- **Firebase Support**: firebase.google.com/support
- **Development Team**: [YOUR_TEAM_EMAIL]
- **On-Call Engineer**: [PHONE_NUMBER]
- **Product Manager**: [EMAIL]

---

## ✅ Deployment Checklist

- [ ] Environment configuration completed
- [ ] Production Firebase project created
- [ ] firebase_options.dart generated for production
- [ ] google-services.json updated for production
- [ ] Admin UID whitelist updated in Firestore rules
- [ ] Firestore rules deployed and tested
- [ ] Cloud Functions deployed and verified
- [ ] App version number updated
- [ ] Production APK/AAB built and signed
- [ ] QA testing completed (all critical flows)
- [ ] Security testing completed
- [ ] Performance testing completed
- [ ] Error monitoring configured
- [ ] Analytics dashboard verified
- [ ] Backup procedures documented
- [ ] Rollback procedures tested
- [ ] Support documentation created
- [ ] Team trained on production procedures

---

## 📚 Additional Resources

- [Firebase Console](https://console.firebase.google.com/)
- [Google Play Console](https://play.google.com/console/)
- [Flutter Deployment Documentation](https://flutter.dev/docs/deployment)
- [Firebase Cloud Functions Best Practices](https://firebase.google.com/docs/functions/best-practices)
- [Firestore Security Rules Documentation](https://firebase.google.com/docs/firestore/security/get-started)

---

**Last Updated**: December 2024
**Version**: 1.0.0
**Maintained By**: RationPoints Development Team
