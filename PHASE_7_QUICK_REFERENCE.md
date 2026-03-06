# Phase 7: Wallet & Points Management - Quick Reference Guide

## 📱 User Journey

### 1. **Access Wallet**
- Tap "Wallet" in bottom navigation OR
- Navigate to `/wallet` route

### 2. **View Balance**
- See current points balance
- See currency equivalent (100 points = 1 unit)
- View latest 3 transactions

### 3. **View Full Transaction History**
- Tap "Transaction History" button OR
- Tap "View All" in transactions section
- Navigate to `/transactions` route
- See all transactions with:
  - Type (Earned/Redeemed/Adjustment)
  - Points delta
  - Balance after
  - Order ID (if applicable)

### 4. **Redeem Points**
- Tap "Redeem Points" button
- Navigate to `/redemption` route
- Select points to redeem (1000, 1500, 2000...)
- See currency conversion preview
- Tap "Confirm Redemption"
- See confirmation screen with:
  - Points redeemed
  - Currency received
  - New balance

---

## 🔑 Key Business Rules

### Points Earning
- **Rate**: Varies per product (points_per_unit)
- **Timing**: Calculated when order is created
- **Credit**: Instant via Cloud Function `onOrderCreated`

### Points Redemption
- **Minimum**: 1000 points
- **Increments**: 500 points
- **Rate**: 100 points = 1 currency unit
- **Processing**: Instant via Cloud Function `redeemPoints`

### Balance Protection
- **Read-only**: Users cannot manually modify balance
- **Atomic Operations**: All changes are transactional
- **Audit Trail**: Every change is logged in `points_transactions`

---

## 🗺️ Route Map

```
/wallet                    → Wallet Overview Screen
/transactions              → Transaction History Screen
/redemption                → Redeem Points Screen
/redemption-confirmation   → Confirmation Screen (with extra data)
```

---

## 🔧 Developer Quick Reference

### Riverpod Providers
```dart
// Balance
ref.watch(walletBalanceProvider)             // int
ref.watch(walletBalanceCurrencyProvider)     // double
ref.watch(canRedeemPointsProvider)           // bool

// Transactions
ref.watch(latestTransactionsProvider((userId: uid, limit: 3)))
ref.watch(allTransactionsProvider(userId))    // Stream
```

### Cloud Function Call
```dart
final functions = FirebaseFunctions.instance;
final callable = functions.httpsCallable('redeemPoints');
final result = await callable.call({'pointsToRedeem': 1000});
```

### Navigation with Extra Data
```dart
// Navigate to confirmation with data
context.push(
  '/redemption-confirmation',
  extra: {
    'pointsRedeemed': 1000,
    'currencyReceived': 10.0,
    'newBalance': 500,
  },
);
```

---

## 🎨 UI Component Patterns

### Balance Card
```dart
Card(
  color: primaryContainer,
  child: Column(
    - Label: "Current Balance"
    - Icon + Points value
    - Currency equivalent
  )
)
```

### Transaction Tile
```dart
Card(
  - Type badge (colored) + Points delta
  - Description
  - Timestamp
  - Balance after + Order ID chip (optional)
  - Tap hint (if orderId exists)
)
```

### Redemption ChoiceChips
```dart
Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [1000, 1500, 2000, ...].map((points) =>
    ChoiceChip(
      label: Text('$points'),
      selected: _selectedPoints == points,
      onSelected: (selected) { ... },
    )
  )
)
```

---

## 🧪 Testing Scenarios

### Scenario 1: First-Time User (0 Points)
1. Open wallet → See balance: 0 points
2. No transactions → Empty state
3. "Redeem Points" disabled
4. Place first order → Earn points
5. Return to wallet → See updated balance + transaction

### Scenario 2: User with 1500 Points
1. Open wallet → See balance: 1500 points ≈ 15 units
2. View transactions → See earning history
3. Tap "Redeem Points" → Enabled
4. Select 1000 points → Preview: 10 units
5. Confirm → Success → New balance: 500 points

### Scenario 3: User with 800 Points (Below Minimum)
1. Open wallet → See balance: 800 points
2. Tap "Redeem Points" → See insufficient balance card
3. Message: "You need 200 more points"
4. Can't proceed with redemption

### Scenario 4: Network Error During Redemption
1. User selects 1000 points, taps confirm
2. Network drops mid-request
3. Error SnackBar shown
4. User can check balance/history
5. User can retry (safe - idempotent)

---

## 🔒 Security Checklist

- [x] Users can only read their own transactions
- [x] Users cannot create/modify transactions
- [x] Users cannot modify their own balance
- [x] Cloud Functions require authentication
- [x] Redemption validates minimum and balance
- [x] Transactions are atomic (all-or-nothing)
- [x] Operations are idempotent (safe to retry)
- [x] Audit trail for all point changes

---

## 📊 Data Models

### PointsTransactionModel
```dart
{
  id: String,
  userId: String,
  type: 'earn' | 'redeem' | 'admin_adjustment',
  pointsDelta: int,          // + for earn, - for redeem
  balanceBefore: int,
  balanceAfter: int,
  description: String,
  orderId: String?,          // Optional
  createdAt: DateTime,
}
```

### UserModel (Points Fields)
```dart
{
  ...
  pointsBalance: int,        // Current balance
  updatedAt: DateTime,       // Last update timestamp
}
```

### OrderModel (Points Fields)
```dart
{
  ...
  total_points_earned: int,  // Calculated by Cloud Function
  items: [
    {
      ...
      points_earned: int,    // Per item points
    }
  ],
}
```

---

## 🚀 Deployment Checklist

### Cloud Functions
```bash
cd functions
npm install
firebase deploy --only functions:redeemPoints
```

### Firestore Rules
```bash
firebase deploy --only firestore:rules
```

### Flutter App
```bash
flutter pub get
flutter analyze
flutter build web --release
# Or for APK:
flutter build apk --release
```

---

## 🐛 Common Issues & Solutions

### Issue 1: "Redeem Points" button always disabled
**Solution**: Check minimum balance. Must have ≥ 1000 points.

### Issue 2: Transactions not showing
**Solution**: 
- Check user is authenticated
- Verify `userId` in transactions collection
- Check Firestore rules allow read access

### Issue 3: Redemption fails with "insufficient balance"
**Solution**: 
- User may have redeemed elsewhere
- Check current balance in Firestore
- Ensure balance hasn't changed

### Issue 4: Cloud Function error "unauthenticated"
**Solution**:
- User session expired
- Redirect to login
- Re-authenticate user

### Issue 5: Points not credited after order
**Solution**:
- Check Cloud Function logs
- Verify `onOrderCreated` triggered
- Check order has `status: 'pending'`
- Ensure `total_points_earned` was 0 on creation

---

## 📞 Support & Documentation

- **Full Documentation**: See `PHASE_7_COMPLETE_DOCUMENTATION.md`
- **Phase 6 Context**: See `PHASE_6_FINAL_SUMMARY.md`
- **Firebase Setup**: See `CLOUD_FUNCTION_DEPLOYMENT_GUIDE.md`
- **Firestore Rules**: See `firestore.rules`
- **Cloud Functions**: See `functions/index.js`

---

## 🎯 Next Steps (Post-Phase 7)

1. **Admin Dashboard**: Manage points across users
2. **Redemption Methods**: Cash-out, vouchers, charity
3. **Points Expiration**: Auto-expire old points
4. **Gifting**: Transfer points between users
5. **Multipliers**: Special events, tier bonuses
6. **Analytics**: Usage reports, redemption trends

---

**Phase 7 is complete and production-ready!** 🚀✅
