# Phase 8: Admin Dashboard - Quick Reference Guide

## 🚀 Quick Start

### Access Admin Dashboard
```
Route: /admin
Requirement: User with isAdmin == true
```

### Deploy Cloud Functions
```bash
cd /home/user/flutter_app/functions
firebase deploy --only functions:awardBonusPoints
```

### Deploy Firestore Rules
```bash
firebase deploy --only firestore:rules
```

---

## 📱 Admin Features

### 1. Product Management
- **Create**: Add new products with name, price, points
- **Read**: View all products (active/inactive)
- **Update**: Edit product details
- **Delete**: Remove products permanently
- **Toggle**: Activate/deactivate products

### 2. Order Monitoring
- **View**: All orders with real-time updates
- **Filter**: By status (all, pending, preparing, out_for_delivery, completed, cancelled)
- **Update**: Change order status through workflow
- **Cancel**: Cancel orders with confirmation

**Order Status Workflow**:
```
pending → preparing → out_for_delivery → completed
    ↓
cancelled (from any state)
```

### 3. User Management
- **View**: All registered users
- **Award Points**: Give bonus points to any user
- **View Transactions**: Check user's points history

---

## 🔐 Security Quick Reference

### Firestore Rules - Admin Access

```javascript
// Helper function
function isAdmin() {
  return isAuthenticated() && 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.isAdmin == true;
}

// Products: Admin full CRUD
allow create, update, delete: if isAdmin();

// Orders: Admin can read/update all
allow read: if isAdmin();
allow update: if isAdmin();

// Users: Admin can read all
allow read: if isAdmin();

// Transactions: Admin can read all
allow read: if isAdmin();
```

### Cloud Function - awardBonusPoints

**Input**:
```json
{
  "userId": "target_user_id",
  "pointsAmount": 500,
  "reason": "Excellent service"
}
```

**Output**:
```json
{
  "success": true,
  "newBalance": 2000,
  "transactionId": "trans_xyz123",
  "message": "Successfully awarded 500 points"
}
```

**Security**:
- ✅ Requires authentication
- ✅ Validates caller is admin
- ✅ Validates positive points
- ✅ Atomic transaction
- ✅ Audit trail

---

## 🌍 Localization Keys

### Admin Dashboard
```dart
l10n.adminDashboard          // "Admin Dashboard"
l10n.welcomeAdmin            // "Welcome, Admin"
l10n.adminFeatures           // "Admin Features"
```

### Product Management
```dart
l10n.productManagement       // "Product Management"
l10n.addProduct              // "Add Product"
l10n.editProduct             // "Edit Product"
l10n.productAdded            // "Product added successfully"
```

### Order Monitoring
```dart
l10n.orderMonitoring         // "Order Monitoring"
l10n.allOrders               // "All Orders"
l10n.startPreparing          // "Start Preparing"
l10n.markCompleted           // "Mark Completed"
```

### User Management
```dart
l10n.userManagement          // "User Management"
l10n.awardBonusPoints        // "Award Bonus Points"
l10n.pointsToAward           // "Points to Award"
```

---

## 🗂️ File Structure

### Admin Screens
```
lib/features/admin/presentation/screens/
├── admin_dashboard_screen.dart         (Main hub)
├── admin_products_screen.dart          (Product CRUD)
├── admin_orders_screen.dart            (Order monitoring)
├── admin_order_detail_screen.dart      (Order details)
└── admin_users_screen.dart             (User management)
```

### Providers
```
lib/features/admin/presentation/providers/
├── admin_order_providers.dart          (Order data)
└── admin_user_providers.dart           (User data)
```

### Backend
```
functions/index.js
├── onOrderCreated                      (Phase 7)
├── redeemPoints                        (Phase 7)
└── awardBonusPoints                    (Phase 8)
```

### Security
```
firestore.rules
└── isAdmin() helper function
    ├── Users: Read all
    ├── Orders: Read/update all
    ├── Products: Full CRUD
    └── Transactions: Read all
```

---

## 🔧 Common Operations

### Create Admin User

**Firebase Console**:
1. Firestore Database
2. `users` collection
3. Select user document
4. Add field: `isAdmin: true` (boolean)

**Admin SDK**:
```javascript
const admin = require('firebase-admin');
admin.initializeApp();
const db = admin.firestore();

await db.collection('users').doc('USER_ID').update({
  isAdmin: true
});
```

### Award Bonus Points (Client-Side)

```dart
final functions = FirebaseFunctions.instance;

try {
  final result = await functions
      .httpsCallable('awardBonusPoints')
      .call({
    'userId': targetUserId,
    'pointsAmount': 500,
    'reason': 'Bonus for excellent service',
  });

  final newBalance = result.data['newBalance'];
  print('New balance: $newBalance');
} catch (e) {
  print('Error: $e');
}
```

### Update Order Status

```dart
await FirebaseFirestore.instance
    .collection('orders')
    .doc(orderId)
    .update({
  'status': 'preparing',
  'updatedAt': FieldValue.serverTimestamp(),
});
```

### Create Product

```dart
await FirebaseFirestore.instance
    .collection('products')
    .add({
  'name_ar': 'أرز',
  'name_fr': 'Riz',
  'price_cents': 50000,  // 500 units
  'points_per_unit': 10,
  'unitLabel': 'kg',
  'isActive': true,
  'createdAt': FieldValue.serverTimestamp(),
});
```

---

## 🧪 Testing Checklist

### UserModel Tests
```bash
flutter test test/features/auth/data/models/user_model_test.dart
```
- ✅ 15 tests should pass

### Manual Testing

**Admin Access**:
- [ ] Admin user can access `/admin` route
- [ ] Non-admin redirected to home
- [ ] Admin dashboard loads successfully

**Product Management**:
- [ ] Create new product
- [ ] Edit existing product
- [ ] Delete product with confirmation
- [ ] Toggle product active status

**Order Monitoring**:
- [ ] View all orders
- [ ] Filter by status
- [ ] Update order status
- [ ] Cancel order with confirmation

**User Management**:
- [ ] View all users
- [ ] Award bonus points
- [ ] View user transactions

**Security**:
- [ ] Non-admin cannot create products
- [ ] Non-admin cannot update order status
- [ ] Non-admin cannot award points
- [ ] Admin can perform all operations

---

## 📊 API Reference

### Cloud Functions

**awardBonusPoints**
```
Type: Callable HTTPS function
Auth: Required (admin only)
Input: { userId, pointsAmount, reason }
Output: { success, newBalance, transactionId, message }
Errors: unauthenticated, permission-denied, not-found, invalid-argument
```

### Firestore Collections

**users**
```
Fields: uid, phoneNumber, fullName, city, isAdmin, pointsBalance, ...
Admin Read: All documents
Admin Write: Cannot modify isAdmin flag
```

**orders**
```
Fields: userId, status, items, total_price_cents, total_points_earned, ...
Admin Read: All documents
Admin Update: status, updatedAt
```

**products**
```
Fields: name_ar, name_fr, price_cents, points_per_unit, isActive, ...
Admin CRUD: Full access
```

**points_transactions**
```
Fields: userId, type, amount, description, awardedBy, balanceBefore, balanceAfter, ...
Admin Read: All documents
Admin Write: Via Cloud Functions only
```

---

## 🚨 Troubleshooting

### Issue: Cannot access admin dashboard
**Solution**: Verify user has `isAdmin: true` in Firestore

### Issue: awardBonusPoints fails with permission-denied
**Solution**: Check caller has `isAdmin: true` in Firestore

### Issue: Product creation fails
**Solution**: Verify Firestore rules deployed and user is admin

### Issue: Order status update fails
**Solution**: Check admin access and Firestore rules

### Issue: Localization keys not found
**Solution**: Run `flutter gen-l10n` to regenerate localization files

---

## 📈 Metrics

**Phase 8 Deliverables**:
- 5 Admin Screens (2,500+ lines)
- 2 Providers
- 1 Cloud Function (180+ lines)
- 62+ Localization Keys × 3 Languages
- 15 Unit Tests (UserModel)
- Updated Firestore Rules
- Complete Documentation

**Security Features**:
- Multi-layer authentication
- Role-based access control
- Admin privilege escalation prevention
- Atomic transactions
- Comprehensive audit trail

---

## 🎯 Next Steps

1. **Deploy** Cloud Functions and Firestore Rules
2. **Create** admin user in Firestore
3. **Test** admin dashboard features
4. **Monitor** Cloud Function logs
5. **Review** Firestore security rules
6. **Plan** Phase 9 enhancements

---

**Phase 8 Status**: ✅ **COMPLETE**  
**Documentation**: `PHASE_8_COMPLETE_DOCUMENTATION.md`  
**Deployment Ready**: Yes

---

*Quick Reference Version*: 1.0  
*Last Updated*: Phase 8 Completion
