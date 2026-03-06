# RationPoints - Loyalty & Rewards Platform 🎁

A Flutter-based mobile application enabling families to purchase semi-wholesale food items and earn redeemable loyalty points.

## 📱 Project Overview

**RationPoints** is a cross-platform mobile app (Android + iOS) built with Flutter and Firebase that allows users to:
- Purchase food items in semi-wholesale quantities
- Earn loyalty points on every purchase
- Redeem points for discounts or cash-out requests
- Track order history and points transactions
- Manage delivery addresses and profile

---

## 🎯 Key Features

### ✅ Implemented (Phase 1-4)
- **Phone Authentication**: OTP-based login system
- **User Profiles**: Profile setup with delivery address, household size, language preference
- **Multi-language Support**: Arabic (RTL), French (LTR), English (ready)
- **Material Design 3**: Modern, accessible UI
- **Firebase Integration**: Auth, Firestore, Cloud Functions ready
- **Clean Architecture**: Feature-first structure with Riverpod state management

### 🚧 In Development
- Product Catalog with search and filtering
- Shopping Cart with real-time calculations
- Order Management with status tracking
- Points Wallet and transaction history
- Points Redemption (discount/cashout)

---

## 🛠️ Tech Stack

### Frontend
- **Flutter**: 3.35.4 (Dart 3.9.2)
- **State Management**: Riverpod 2.5.2
- **Navigation**: GoRouter 14.8.2
- **Localization**: flutter_localizations (built-in)
- **Data Models**: Freezed + json_serializable (pending generation)
- **UI**: Material Design 3

### Backend
- **Firebase Authentication**: Phone/OTP authentication
- **Cloud Firestore**: NoSQL database
- **Cloud Functions**: Server-side business logic (Node.js/TypeScript)
- **Firebase Storage**: Product images (planned)
- **Firebase Emulators**: Local development environment

### Additional Packages
- `firebase_core: 3.6.0`
- `firebase_auth: 5.3.3`
- `cloud_firestore: 5.4.4`
- `cloud_functions: 5.1.3`
- `intl: 0.20.1`
- `hive: 2.2.3` + `hive_flutter: 1.1.0` (offline storage)

---

## 📂 Project Structure

```
ration_points/
├── lib/
│   ├── core/                       # Shared utilities
│   │   ├── config/                # App configuration
│   │   ├── constants/             # Business rules & constants
│   │   ├── theme/                 # Material Design 3 theme
│   │   ├── widgets/               # Reusable widgets
│   │   ├── errors/                # Error handling
│   │   └── utils/                 # Helper functions
│   ├── features/                   # Feature-first architecture
│   │   ├── auth/                  # ✅ Authentication & Profile
│   │   ├── catalog/               # 🚧 Product browsing
│   │   ├── cart_checkout/         # 🚧 Shopping cart & checkout
│   │   ├── orders/                # 🚧 Order management
│   │   ├── wallet/                # 🚧 Points & transactions
│   │   ├── redemption/            # 🚧 Points redemption
│   │   └── settings/              # 🚧 App settings
│   ├── l10n/                      # Localization files
│   │   ├── app_ar.arb            # Arabic translations
│   │   ├── app_fr.arb            # French translations
│   │   └── app_en.arb            # English translations
│   ├── app.dart                   # App widget configuration
│   └── main.dart                  # Entry point
├── functions/                      # Cloud Functions (Node.js)
│   ├── src/
│   │   ├── onOrderCreated.ts     # Points calculation
│   │   ├── redeemPoints.ts       # Redemption logic
│   │   └── index.ts              # Function exports
│   ├── package.json
│   └── tsconfig.json
├── android/                        # Android configuration
├── ios/                           # iOS configuration
├── test/                          # Unit & widget tests
├── pubspec.yaml                   # Flutter dependencies
├── firebase.json                  # Firebase configuration
├── .firebaserc                    # Firebase project aliases
└── README.md                      # This file
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.35.4+ (Dart 3.9.2)
- Node.js 18+ (for Cloud Functions)
- Firebase CLI: `npm install -g firebase-tools`
- Android Studio / Xcode (for mobile development)
- VS Code with Flutter/Dart extensions (recommended)

### 1. Clone & Setup
```bash
# Clone the repository
git clone <repository-url>
cd ration_points

# Install Flutter dependencies
flutter pub get

# Generate localization files
flutter gen-l10n

# (Optional) Generate Freezed models when build_runner is fixed
# dart run build_runner build --delete-conflicting-outputs
```

### 2. Firebase Setup

#### Option A: Use Firebase Emulators (Recommended for Development)
```bash
# Install Firebase Emulators
firebase init emulators
# Select: Authentication, Firestore, Functions

# Start emulators
firebase emulators:start

# In lib/core/config/firebase_config.dart, ensure:
# useEmulators = true;
```

#### Option B: Use Real Firebase Project
```bash
# Login to Firebase
firebase login

# Create a new project or select existing
firebase projects:list

# Configure FlutterFire
flutterfire configure

# This generates firebase_options.dart with your project config

# In lib/core/config/firebase_config.dart, set:
# useEmulators = false;
```

**See `FIREBASE_SETUP.md` for detailed instructions.**

### 3. Seed Sample Data (After Firestore is ready)
```bash
# TODO: Create seed script to populate:
# - products collection (15-20 items)
# - configuration document (business rules)

# For now, manually add via Firebase Console or emulator UI
```

### 4. Run the App
```bash
# Start Flutter app (Android)
flutter run -d android

# Start Flutter app (iOS)
flutter run -d ios

# Or run in debug mode with hot reload
flutter run
```

---

## 🔧 Development Commands

### Code Quality
```bash
# Analyze code for issues
flutter analyze

# Format code
dart format .

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/
```

### Build Commands
```bash
# Build APK (Android)
flutter build apk --release

# Build App Bundle (Android)
flutter build appbundle --release

# Build iOS (requires macOS)
flutter build ios --release
```

### Firebase Commands
```bash
# Deploy Cloud Functions
cd functions
npm run deploy

# Deploy Firestore rules
firebase deploy --only firestore:rules

# Deploy Firestore indexes
firebase deploy --only firestore:indexes
```

---

## 🌍 Localization

The app supports three languages:

| Language | Code | Direction | Status |
|----------|------|-----------|--------|
| Arabic   | `ar` | RTL       | ✅ Complete |
| French   | `fr` | LTR       | ✅ Complete |
| English  | `en` | LTR       | 🚧 Ready (not enabled) |

### Adding New Translations
1. Edit `lib/l10n/app_<locale>.arb` files
2. Run `flutter gen-l10n` to regenerate
3. Use `AppLocalizations.of(context)!.yourKey` in widgets

---

## 📊 Data Models

### User
```dart
{
  "uid": "firebase_user_id",
  "fullName": "أحمد بن علي",
  "phoneNumber": "+213555123456",
  "city": "الجزائر",
  "primaryAddress": "شارع الاستقلال، حي النصر",
  "householdSize": 5,
  "preferredLanguage": "ar",
  "pointsBalance": 1250,  // Only modifiable via Cloud Functions
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": "2024-01-15T10:30:00Z"
}
```

### Product
```dart
{
  "id": "prod_001",
  "name_ar": "أرز بسمتي",
  "name_fr": "Riz Basmati",
  "description_ar": "أرز بسمتي فاخر من الهند",
  "description_fr": "Riz Basmati premium d'Inde",
  "price_cents": 45000,  // 450.00 units
  "unitLabel_ar": "كيس 10 كغ",
  "unitLabel_fr": "Sac de 10kg",
  "points_per_unit": 45,
  "imageUrl": "https://storage.googleapis.com/.../rice.jpg",
  "isActive": true,
  "createdAt": "2024-01-15T10:00:00Z",
  "updatedAt": "2024-01-15T10:00:00Z"
}
```

### Order (see PHASE_4_COMPLETE.md for complete schema)
```dart
{
  "id": "order_001",
  "userId": "firebase_user_id",
  "status": "pending",  // pending | preparing | out_for_delivery | completed | cancelled
  "payment_method": "cash_on_delivery",
  "payment_status": "unpaid",  // unpaid | paid
  "total_price_cents": 145000,
  "total_points_earned": 145,
  "deliveryAddress": "شارع الاستقلال، حي النصر، الجزائر",
  "items": [...],  // Array of OrderItem
  "createdAt": "2024-01-15T14:30:00Z"
}
```

---

## 🔐 Security & Business Rules

### Authentication
- Phone number + OTP (6 digits)
- Profile completion required before app access
- Automatic auth state persistence

### Points System
- **Earning**: 1 point per unit of currency spent (configurable)
- **Conversion**: 100 points = 1 unit of currency
- **Minimum Redemption**: 1,000 points
- **Maximum Discount**: 50% of order total
- **Balance Updates**: Server-side only (Cloud Functions)
- **Transaction Logging**: All point changes recorded

### Order Constraints
- **Minimum Order Value**: 500 currency units
- **Maximum Items**: 50 items per order (soft limit)
- **Payment Method**: Cash on Delivery only (MVP)
- **Delivery**: Store/warehouse fulfillment

---

## 📈 Development Roadmap

### Phase 1: Understanding ✅
- Requirements gathering
- Architecture decisions
- Data model design

### Phase 2: Architecture & Data Models ✅
- Clean architecture setup
- Firestore schema design
- Riverpod state management plan

### Phase 3: Project Skeleton ✅
- Flutter project setup
- Feature-first folder structure
- Navigation with GoRouter
- Localization setup (AR/FR/EN)
- Material Design 3 theme
- Firebase configuration

### Phase 4: Auth Flow ✅
- Phone authentication (OTP)
- User profile setup
- Auth state management
- Router auth guards
- Profile completion flow

### Phase 5: Catalog & Cart 🚧
- Product catalog display
- Product search & filtering
- Shopping cart state
- Cart persistence
- Sample product data seeding

### Phase 6: Checkout & Orders 🚧
- Order creation flow
- Order summary & confirmation
- Order status tracking
- Order history screen
- Cloud Function: `onOrderCreated`

### Phase 7: Wallet & Points 🚧
- Points wallet display
- Transaction history
- Points earning notifications
- Real-time points updates

### Phase 8: Redemption 🚧
- Redemption flow (discount/cashout)
- Cloud Function: `redeemPoints`
- Redemption request management
- Admin approval workflow (optional)

### Phase 9: Polish & Testing 🚧
- Unit tests for business logic
- Widget tests for UI components
- Integration tests for critical flows
- Performance optimization
- Accessibility improvements

### Phase 10: Deployment 🚧
- Production Firebase configuration
- Android APK signing
- iOS provisioning
- App Store / Play Store submission

---

## 🐛 Known Issues & TODOs

### Critical
- [ ] Fix Freezed code generation (`build_runner` Dart SDK issue)
- [ ] Implement Firestore security rules (pointsBalance protection)
- [ ] Test with Firebase Emulators
- [ ] Create Cloud Functions for points calculation

### High Priority
- [ ] Implement product catalog UI
- [ ] Build shopping cart functionality
- [ ] Create order placement flow
- [ ] Design points wallet screen
- [ ] Implement redemption flow

### Medium Priority
- [ ] Add product image uploads (Firebase Storage)
- [ ] Implement profile editing
- [ ] Add order status notifications
- [ ] Create admin panel for order management
- [ ] Support multiple delivery addresses

### Low Priority
- [ ] Add international phone number support
- [ ] Implement push notifications
- [ ] Add dark mode theme
- [ ] Create onboarding tutorial
- [ ] Add app analytics

---

## 📚 Documentation

- **PHASE_3_COMPLETE.md**: Project skeleton and navigation setup
- **PHASE_4_COMPLETE.md**: Authentication flow implementation details
- **FIREBASE_SETUP.md**: Firebase configuration and emulator setup guide
- **functions/README.md**: Cloud Functions documentation (to be created)

---

## 👥 Contributing

This is an MVP project. Contribution guidelines will be added once core features are complete.

---

## 📄 License

[Add license information here]

---

## 🆘 Support

For questions or issues:
1. Check existing documentation in `/docs` and `PHASE_*.md` files
2. Review Firebase setup in `FIREBASE_SETUP.md`
3. Check Cloud Functions logs: `firebase functions:log`
4. Review Firestore data in Firebase Console or Emulator UI

---

**Last Updated**: January 2024  
**Current Phase**: Phase 4 Complete ✅  
**Next Phase**: Phase 5 - Catalog & Cart 🚧
