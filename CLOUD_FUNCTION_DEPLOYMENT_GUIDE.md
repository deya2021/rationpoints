# Cloud Function Deployment Guide

## Prerequisites

Before deploying the Cloud Function, ensure you have:

1. **Firebase Project**: Active Firebase project with Firestore enabled
2. **Firebase CLI**: Install globally with `npm install -g firebase-tools`
3. **Node.js**: Version 18 or higher
4. **Firebase Admin SDK**: Service account credentials

---

## Step 1: Initialize Firebase (If Not Already Done)

```bash
# Login to Firebase
firebase login

# Initialize Firebase in your project
cd /home/user/flutter_app
firebase init

# Select:
# - Functions: Configure Cloud Functions
# - Firestore: Configure security rules

# Choose existing project or create new one
# Select JavaScript or TypeScript (we're using JavaScript)
# Install dependencies with npm
```

---

## Step 2: Install Dependencies

```bash
cd /home/user/flutter_app/functions
npm install
```

**Required packages** (already in `package.json`):
- `firebase-admin`: ^12.0.0
- `firebase-functions`: ^5.0.0

---

## Step 3: Test Locally with Firebase Emulators

```bash
# Start Firebase emulators (optional but recommended)
cd /home/user/flutter_app
firebase emulators:start
```

**Emulator Features:**
- Test Cloud Functions locally
- Test Firestore rules
- Test without affecting production data
- View logs and debug issues

**Test the function:**
1. Create a test order in Firestore via emulator UI
2. Watch function trigger in logs
3. Verify points calculation
4. Check user balance update
5. Verify transaction record creation

---

## Step 4: Deploy Cloud Functions

```bash
# Deploy only functions (recommended for first deploy)
cd /home/user/flutter_app
firebase deploy --only functions

# Or deploy all (functions + rules)
firebase deploy
```

**Expected output:**
```
✔  functions: Finished running predeploy script.
i  functions: ensuring required API cloudfunctions.googleapis.com is enabled...
✔  functions: required API cloudfunctions.googleapis.com is enabled
i  functions: preparing functions directory for uploading...
i  functions: packaged functions (X KB) for uploading
✔  functions: functions folder uploaded successfully
i  functions: creating Node.js 18 function onOrderCreated(us-central1)...
✔  functions[onOrderCreated(us-central1)]: Successful create operation.
Function URL (onOrderCreated): https://us-central1-PROJECT_ID.cloudfunctions.net/onOrderCreated

✔  Deploy complete!
```

---

## Step 5: Deploy Firestore Security Rules

```bash
# Deploy security rules
firebase deploy --only firestore:rules
```

**Verify deployment:**
```bash
# Check rules in Firebase Console
# Go to: Firestore Database → Rules
```

---

## Step 6: Verify Deployment

### Check Function Status

```bash
# List deployed functions
firebase functions:list

# Expected output:
# ┌─────────────────┬───────────────────────────┬────────┐
# │ Function        │ Version                   │ Trigger│
# ├─────────────────┼───────────────────────────┼────────┤
# │ onOrderCreated  │ projects/PROJECT_ID/...   │ Event  │
# └─────────────────┴───────────────────────────┴────────┘
```

### View Function Logs

```bash
# Stream real-time logs
firebase functions:log

# View recent logs
firebase functions:log --only onOrderCreated
```

### Test in Production

1. **Create a test order** via Flutter app
2. **Check Firebase Console**:
   - Go to Functions → Dashboard
   - Verify function executed
   - Check execution count and success rate
3. **Verify in Firestore**:
   - Check order document has `total_points_earned > 0`
   - Check user document has updated `pointsBalance`
   - Check `points_transactions` collection has new record

---

## Step 7: Monitor and Debug

### Firebase Console Monitoring

**Functions Dashboard:**
- Go to: Firebase Console → Functions
- View metrics:
  - Invocations (executions)
  - Error rate
  - Execution time
  - Active instances

**Logs:**
- Go to: Firebase Console → Functions → Logs
- Filter by function name
- Search for errors

**Cloud Function Error Logs (Custom):**
```javascript
// Check custom error logs in Firestore
db.collection('cloud_function_errors')
  .orderBy('timestamp', 'desc')
  .limit(50)
  .get();
```

### Common Issues and Solutions

#### Issue 1: Function Not Triggering

**Symptoms:**
- Order created but points remain 0
- No logs in Firebase Console

**Solutions:**
1. Check function deployed: `firebase functions:list`
2. Check Firestore rules allow Cloud Function writes
3. Verify trigger path matches: `orders/{orderId}`
4. Check function logs for errors

#### Issue 2: Points Not Calculating

**Symptoms:**
- Function executes but points still 0
- Error in logs

**Solutions:**
1. Check order has `status = 'pending'`
2. Verify user document exists
3. Check items array has valid data
4. Review function logs for errors

#### Issue 3: Duplicate Points

**Symptoms:**
- Points credited multiple times
- User balance higher than expected

**Solutions:**
1. Verify idempotency check is working
2. Check `total_points_earned` before function runs
3. Review `points_transactions` for duplicates
4. Manually adjust balance if needed

---

## Step 8: Update Function (After Code Changes)

```bash
# Make changes to functions/index.js
# Then redeploy
firebase deploy --only functions

# Or redeploy specific function
firebase deploy --only functions:onOrderCreated
```

---

## Environment Variables (Optional)

If you need environment variables:

```bash
# Set config
firebase functions:config:set someservice.key="THE API KEY"

# Get config
firebase functions:config:get

# Access in code
const apiKey = functions.config().someservice.key;
```

---

## Cost Optimization

**Firebase Functions Pricing:**
- Free tier: 125K invocations/month
- After free tier: $0.40 per million invocations
- Compute time: $0.0000025 per 100ms

**Our function usage:**
- Average execution time: ~1-2 seconds
- Estimated invocations: 1 per order
- Expected cost: Very low (within free tier for most apps)

**Optimize costs:**
1. Use idempotency to prevent duplicate executions
2. Keep function execution time minimal
3. Use efficient Firestore queries
4. Monitor usage in Firebase Console

---

## Security Best Practices

1. **Never expose service account keys** in client code
2. **Use Firestore security rules** to restrict client access
3. **Validate all inputs** in Cloud Functions
4. **Use transactions** for atomic updates
5. **Implement idempotency** to prevent duplicate operations
6. **Log errors** for monitoring
7. **Use environment variables** for sensitive data

---

## Backup and Rollback

### Backup Current Function

```bash
# Download current function code
firebase functions:config:clone --prefix backup

# Save in version control (Git)
git add functions/
git commit -m "Backup before deployment"
```

### Rollback to Previous Version

```bash
# If deployment fails, rollback
# Note: Firebase doesn't have built-in rollback
# Best practice: Keep previous version in Git

# Restore from Git
git checkout HEAD~1 functions/
firebase deploy --only functions
```

---

## Testing Checklist

Before deploying to production:

- [ ] Test locally with Firebase Emulators
- [ ] Verify points calculation is correct
- [ ] Test idempotency (create same order twice)
- [ ] Test with invalid data (missing fields)
- [ ] Test with non-existent user
- [ ] Test transaction atomicity
- [ ] Review security rules
- [ ] Check error logging works
- [ ] Verify performance (execution time)
- [ ] Test in staging environment first

---

## Production Deployment Workflow

1. **Develop** in local environment with emulators
2. **Test** thoroughly with various scenarios
3. **Deploy to staging** (if available)
4. **Monitor staging** for 24-48 hours
5. **Deploy to production** during low-traffic period
6. **Monitor production** closely for first few hours
7. **Verify** with real orders
8. **Document** any issues and solutions

---

## Support and Resources

**Firebase Documentation:**
- Cloud Functions: https://firebase.google.com/docs/functions
- Firestore: https://firebase.google.com/docs/firestore
- Security Rules: https://firebase.google.com/docs/rules

**Community:**
- Stack Overflow: Tag `firebase` or `google-cloud-functions`
- Firebase Discord: https://discord.gg/firebase
- GitHub Discussions: Firebase repos

**Monitoring Tools:**
- Firebase Console: https://console.firebase.google.com
- Cloud Functions Dashboard
- Firestore usage dashboard
- Error Reporting

---

## Appendix: Complete Deployment Script

```bash
#!/bin/bash
# deploy_cloud_functions.sh

echo "🚀 Starting Cloud Function deployment..."

# Navigate to project directory
cd /home/user/flutter_app

# Install dependencies
echo "📦 Installing dependencies..."
cd functions
npm install

# Run linter (optional)
echo "🔍 Running linter..."
npm run lint || true

# Deploy functions
echo "☁️  Deploying Cloud Functions..."
cd ..
firebase deploy --only functions

# Deploy security rules
echo "🔒 Deploying Firestore Security Rules..."
firebase deploy --only firestore:rules

# Check deployment status
echo "✅ Checking function status..."
firebase functions:list

echo "🎉 Deployment complete!"
echo "📊 Monitor your functions:"
echo "   firebase functions:log"
echo ""
echo "🌐 Test your deployment:"
echo "   Create an order in your Flutter app"
echo "   Check Firebase Console for execution logs"
```

**Make executable:**
```bash
chmod +x deploy_cloud_functions.sh
```

**Run:**
```bash
./deploy_cloud_functions.sh
```

---

**Last Updated:** 2025-12-06  
**Version:** 1.0.0  
**Function:** onOrderCreated (Points Calculation)
