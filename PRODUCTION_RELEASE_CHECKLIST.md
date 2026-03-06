# ✅ Production Release Checklist - RationPoints

**Release Version**: 1.0.0  
**Target Platform**: Android (APK/AAB)  
**Release Date**: [TO BE DETERMINED]

---

## Pre-Release Configuration

### Firebase Setup
- [ ] Production Firebase project created
- [ ] Blaze (Pay-as-you-go) plan activated
- [ ] `firebase_options.dart` generated for production
- [ ] `google-services.json` updated for production
- [ ] Admin UID whitelist configured in `firestore_production.rules`
- [ ] Firebase App Check enabled
- [ ] Firestore automatic backups enabled
- [ ] Cloud Functions billing alerts configured

### Security Configuration
- [ ] Production Firestore rules deployed (`firestore_production.rules`)
- [ ] Hardened Cloud Functions deployed (`index_hardened.js`)
- [ ] Admin accounts configured with 2FA
- [ ] Firebase Console access permissions reviewed
- [ ] API keys restricted to production domains
- [ ] Privacy Policy published
- [ ] Terms of Service published

### App Configuration
- [ ] App version updated in `pubspec.yaml`
- [ ] Build number incremented
- [ ] Release signing key generated
- [ ] `key.properties` configured
- [ ] ProGuard rules configured
- [ ] App name verified (English/Arabic/French)
- [ ] App icon verified (all resolutions)

---

## Functional Testing

### 1. Authentication & User Management
- [ ] Phone number authentication (OTP)
- [ ] OTP code verification
- [ ] Code resend functionality
- [ ] User profile creation
- [ ] Profile information updates (name, city, address)
- [ ] Household size selection
- [ ] Language preference switching
- [ ] Session persistence across app restarts
- [ ] Logout functionality
- [ ] Invalid phone number handling
- [ ] Expired code handling

### 2. Product Catalog
- [ ] Product list display (with images)
- [ ] Product search functionality
- [ ] Product filtering (if implemented)
- [ ] Product detail view
- [ ] Price display (د.ج currency)
- [ ] Points per unit display
- [ ] Out of stock handling
- [ ] Localized product names (AR/FR)
- [ ] Localized descriptions (AR/FR)
- [ ] Image loading and caching

### 3. Shopping Cart
- [ ] Add product to cart
- [ ] Update quantity in cart
- [ ] Remove product from cart
- [ ] Clear entire cart
- [ ] Cart persistence (survives app restart)
- [ ] Cart total calculation
- [ ] Points calculation preview
- [ ] Minimum order value validation (500 DZD)
- [ ] Maximum items limit (50 items)
- [ ] Empty cart state display

### 4. Checkout & Orders
- [ ] Delivery address display
- [ ] Edit delivery address
- [ ] Order summary review
- [ ] Payment method display (Cash on Delivery)
- [ ] Order confirmation
- [ ] Order placement success
- [ ] Cart clearing after order
- [ ] Order creation with correct data
- [ ] Points calculation trigger (Cloud Function)
- [ ] Order appears in order history
- [ ] Order details display
- [ ] Order status display
- [ ] Failed order handling
- [ ] Network error handling

### 5. Wallet & Points
- [ ] Points balance display
- [ ] Points balance updates after order
- [ ] Transaction history display
- [ ] Transaction types (earn, redeem, bonus)
- [ ] Transaction details (order ID, description)
- [ ] Balance before/after display
- [ ] Points to currency conversion
- [ ] Minimum redemption display
- [ ] Empty transaction state

### 6. Points Redemption
- [ ] Redemption amount selection
- [ ] Minimum redemption validation (100 DZD)
- [ ] Maximum redemption limit (10,000 DZD)
- [ ] Insufficient points handling
- [ ] Currency conversion display
- [ ] Redemption confirmation dialog
- [ ] Successful redemption flow
- [ ] Balance update after redemption
- [ ] Transaction record creation
- [ ] Failed redemption handling

### 7. Order History
- [ ] Order list display
- [ ] Order sorting (newest first)
- [ ] Order status labels
- [ ] Order total display
- [ ] Points earned display
- [ ] Order detail navigation
- [ ] Order items list
- [ ] Item quantities and prices
- [ ] Order timeline (if implemented)
- [ ] Empty orders state

### 8. Admin Dashboard (Admin Users Only)
- [ ] Admin access control (non-admins blocked)
- [ ] Dashboard statistics display
- [ ] Today's orders count
- [ ] Revenue display
- [ ] Pending/completed order counts
- [ ] Navigation to admin features
- [ ] Logout functionality

### 9. Admin Product Management
- [ ] Product list (including inactive)
- [ ] Add new product
- [ ] Edit existing product
- [ ] Delete product (soft delete)
- [ ] Toggle product active/inactive
- [ ] Show/hide inactive products
- [ ] Product image URL validation
- [ ] Price validation (positive numbers)
- [ ] Points per unit validation
- [ ] Bilingual name entry (AR/FR)
- [ ] Bilingual description entry (AR/FR)
- [ ] Form validation messages
- [ ] Success/error feedback

### 10. Admin Order Monitoring
- [ ] All orders list display
- [ ] Order status filter (all/pending/completed/cancelled)
- [ ] Order search by ID or customer
- [ ] Order detail view
- [ ] Update order status
- [ ] Cancel order functionality
- [ ] Order items display
- [ ] Customer information display
- [ ] Status change confirmation dialogs
- [ ] Status update success feedback

### 11. Admin User Management
- [ ] User list display
- [ ] User search functionality
- [ ] User details view
- [ ] Points balance display
- [ ] Order history per user
- [ ] Award bonus points dialog
- [ ] Points amount validation
- [ ] Reason requirement
- [ ] Bonus points success feedback
- [ ] View user transactions
- [ ] User statistics display

### 12. Admin Analytics Dashboard
- [ ] KPI cards display:
  - [ ] Total users
  - [ ] Active users (last 7 days)
  - [ ] Total orders
  - [ ] Completed orders percentage
  - [ ] Total revenue
  - [ ] Total points earned
  - [ ] Total points redeemed
- [ ] Orders Over Time chart (line)
- [ ] Revenue by Day chart (bar)
- [ ] Points Earned vs Redeemed chart (dual line)
- [ ] Top Products chart (pie)
- [ ] Date range filter (7 days / 30 days / this year)
- [ ] Chart loading states
- [ ] Chart error handling
- [ ] Data refresh functionality

---

## Localization Testing

### Arabic (العربية)
- [ ] All screens display Arabic correctly
- [ ] RTL layout working properly
- [ ] Arabic numerals displayed
- [ ] Product names in Arabic
- [ ] Error messages in Arabic
- [ ] Button labels in Arabic
- [ ] Navigation in Arabic

### French (Français)
- [ ] All screens display French correctly
- [ ] Product names in French
- [ ] Error messages in French
- [ ] Button labels in French
- [ ] Proper French formatting

### English
- [ ] Fallback language working
- [ ] All admin screens in English
- [ ] Error messages clear and helpful

---

## Performance Testing

### App Performance
- [ ] App startup time < 3 seconds
- [ ] Screen transition animations smooth (60fps)
- [ ] List scrolling smooth
- [ ] Image loading doesn't block UI
- [ ] No memory leaks during extended use
- [ ] Offline behavior graceful
- [ ] Network error recovery

### Firebase Performance
- [ ] Firestore query response time < 1 second
- [ ] Cloud Function execution time < 5 seconds
- [ ] No excessive read/write operations
- [ ] Efficient data fetching (pagination)
- [ ] Proper use of StreamProvider vs FutureProvider

### Build Artifacts
- [ ] APK size < 50MB
- [ ] AAB size < 40MB
- [ ] ProGuard optimization applied
- [ ] Unused resources removed
- [ ] No debug symbols in release build

---

## Security Testing

### Authentication Security
- [ ] Unauthenticated access blocked
- [ ] Session tokens validated
- [ ] Token refresh working
- [ ] Expired token handling
- [ ] Concurrent session handling

### Authorization Testing
- [ ] Non-admin cannot access admin features
- [ ] Users can only see their own data
- [ ] Admin verification working correctly
- [ ] Privilege escalation attempts blocked

### Data Validation
- [ ] Negative price inputs rejected
- [ ] Negative points inputs rejected
- [ ] SQL injection attempts blocked (N/A for Firestore)
- [ ] XSS attempts sanitized
- [ ] Excessive input length rejected
- [ ] Special characters handled correctly

### Firestore Rules Testing
- [ ] Users cannot modify other users' data
- [ ] Users cannot modify their points balance
- [ ] Users cannot promote themselves to admin
- [ ] Orders cannot be modified after creation
- [ ] Transactions are immutable
- [ ] Product price manipulation blocked
- [ ] Maximum limits enforced

---

## Error Handling Testing

### Network Errors
- [ ] No internet connection handling
- [ ] Timeout error handling
- [ ] Server error handling (500, 503)
- [ ] Retry mechanism working
- [ ] User-friendly error messages

### Business Logic Errors
- [ ] Insufficient points handled gracefully
- [ ] Out of stock products handled
- [ ] Minimum order value enforced
- [ ] Maximum items limit enforced
- [ ] Invalid input rejected with clear messages

### Global Error Handler
- [ ] Unhandled exceptions caught
- [ ] Error logs created in Firestore
- [ ] User shown appropriate error message
- [ ] App doesn't crash on errors
- [ ] Error logging doesn't fail app

---

## Cloud Functions Testing

### onOrderCreated Function
- [ ] Triggered on order creation
- [ ] Points calculated correctly
- [ ] User balance updated
- [ ] Transaction record created
- [ ] Idempotency working (no double-credit)
- [ ] Error logging working
- [ ] Retry logic working
- [ ] Timeout handling (60 seconds)

### awardBonusPoints Function
- [ ] Admin authentication required
- [ ] Admin role verified
- [ ] Points amount validated
- [ ] Reason required and validated
- [ ] User balance updated
- [ ] Transaction record created
- [ ] Error handling working
- [ ] Audit trail captured (awarded_by)

---

## Deployment Verification

### Firebase Deployment
- [ ] Firestore rules deployed to production
- [ ] Cloud Functions deployed to production
- [ ] Functions accessible and responding
- [ ] Function logs visible in Firebase Console
- [ ] Firestore indexes created automatically
- [ ] Firebase Hosting deployed (if using)

### Build Verification
- [ ] APK signed with release key
- [ ] AAB signed with release key
- [ ] APK installs on physical device
- [ ] AAB upload to Play Console successful
- [ ] App launches without crashes
- [ ] No debug logging in release build
- [ ] Version number matches planned release

---

## Post-Deployment Monitoring

### Initial 24 Hours
- [ ] Monitor Cloud Function error rate
- [ ] Monitor Firestore read/write usage
- [ ] Monitor app crash rate
- [ ] Check error logs collection
- [ ] Verify user registration working
- [ ] Verify order placement working
- [ ] Monitor user feedback channels

### First Week
- [ ] Review analytics data
- [ ] Check for performance issues
- [ ] Monitor billing/usage
- [ ] Review security logs
- [ ] Check for unauthorized access attempts
- [ ] Verify backup schedule working

---

## Rollback Plan

### Preparation
- [ ] Previous APK/AAB version backed up
- [ ] Previous Firebase rules backed up
- [ ] Previous Cloud Functions backed up
- [ ] Rollback procedure documented
- [ ] Team trained on rollback process

### Rollback Triggers
- [ ] Critical security vulnerability discovered
- [ ] App crash rate > 5%
- [ ] Cloud Function failure rate > 10%
- [ ] Major functional bug affecting orders/payments
- [ ] Data corruption detected

---

## Sign-Off

### Development Team
- [ ] Code review completed
- [ ] Unit tests passing
- [ ] Integration tests passing
- [ ] Documentation completed

### QA Team
- [ ] All functional tests passed
- [ ] All security tests passed
- [ ] All performance tests passed
- [ ] No critical bugs open

### Product Owner
- [ ] Features verified
- [ ] User flows approved
- [ ] Localization approved
- [ ] Ready for production release

### DevOps/Infrastructure
- [ ] Firebase configuration verified
- [ ] Cloud Functions deployed
- [ ] Firestore rules deployed
- [ ] Monitoring configured
- [ ] Backup strategy in place

---

## Final Approval

**Release Manager**: _________________________  
**Date**: _________________________  
**Build Number**: _________________________  
**Approved**: [ ] YES  [ ] NO

**Notes**:
_________________________________________________________________
_________________________________________________________________
_________________________________________________________________

---

**Document Version**: 1.0  
**Last Updated**: December 2024
