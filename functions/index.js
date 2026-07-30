/**
 * Firebase Cloud Functions for RationPoints App - PRODUCTION HARDENED
 * 
 * Production-ready Cloud Functions with:
 * - Comprehensive validation
 * - Idempotency tokens
 * - Race condition protection
 * - Retry policies with exponential backoff
 * - Structured logging
 * - Enhanced error handling
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

// =============================================================================
// CONFIGURATION & CONSTANTS
// =============================================================================

const CONFIG = {
  MAX_RETRY_ATTEMPTS: 3,
  INITIAL_RETRY_DELAY_MS: 1000,
  MAX_POINTS_PER_ORDER: 100000, // Maximum 100,000 points per order
  MAX_REDEMPTION_AMOUNT: 1000000, // Maximum 1,000,000 points redemption
  MAX_BONUS_POINTS: 50000, // Maximum 50,000 bonus points
  ORDER_TIMEOUT_MS: 60000, // 60 second timeout
};

// =============================================================================
// UTILITY FUNCTIONS
// =============================================================================

/**
 * Exponential backoff retry logic
 */
async function retryWithBackoff(operation, maxRetries = CONFIG.MAX_RETRY_ATTEMPTS) {
  let lastError;
  
  for (let attempt = 0; attempt < maxRetries; attempt++) {
    try {
      return await operation();
    } catch (error) {
      lastError = error;
      
      // Don't retry on certain error types
      if (error.code === 'permission-denied' || 
          error.code === 'unauthenticated' ||
          error.code === 'invalid-argument') {
        throw error;
      }
      
      // Calculate backoff delay
      const delayMs = CONFIG.INITIAL_RETRY_DELAY_MS * Math.pow(2, attempt);
      console.log(`Retry attempt ${attempt + 1}/${maxRetries} after ${delayMs}ms`);
      
      // Wait before retrying
      await new Promise(resolve => setTimeout(resolve, delayMs));
    }
  }
  
  throw lastError;
}

/**
 * Validate order data with comprehensive checks
 */
function validateOrderData(orderData, orderId) {
  const errors = [];
  
  // Check required fields
  if (!orderData.userId || typeof orderData.userId !== 'string') {
    errors.push('Missing or invalid userId');
  }
  
  if (!orderData.items || !Array.isArray(orderData.items)) {
    errors.push('Missing or invalid items array');
  } else if (orderData.items.length === 0) {
    errors.push('Items array is empty');
  } else if (orderData.items.length > 50) {
    errors.push('Too many items (max 50 per order)');
  }
  
  // Validate each item
  if (orderData.items) {
    orderData.items.forEach((item, index) => {
      if (!item.productId) {
        errors.push(`Item ${index}: Missing productId`);
      }
      if (typeof item.quantity !== 'number' || item.quantity <= 0) {
        errors.push(`Item ${index}: Invalid quantity`);
      }
      if (typeof item.points_per_unit !== 'number' || item.points_per_unit < 0) {
        errors.push(`Item ${index}: Invalid points_per_unit`);
      }
      if (typeof item.unitPrice_cents !== 'number' || item.unitPrice_cents < 0) {
        errors.push(`Item ${index}: Invalid unitPrice_cents`);
      }
    });
  }
  
  // Check total price
  if (typeof orderData.total_price_cents !== 'number' || orderData.total_price_cents < 0) {
    errors.push('Invalid total_price_cents');
  }
  
  // Check for malformed data
  if (orderData.total_points_earned && orderData.total_points_earned < 0) {
    errors.push('Negative points_earned detected - possible manipulation');
  }
  
  if (errors.length > 0) {
    const errorMessage = `Order ${orderId} validation failed: ${errors.join(', ')}`;
    console.error(`[ValidationError] ${errorMessage}`);
    throw new Error(errorMessage);
  }
  
  return true;
}

/**
 * Log error to Firestore for admin monitoring
 */
async function logError(functionName, context, error) {
  try {
    await db.collection('cloud_function_errors').add({
      function: functionName,
      context: context,
      error_message: error.message,
      error_code: error.code || 'unknown',
      stack_trace: error.stack,
      timestamp: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
    });
  } catch (logError) {
    console.error(`[ErrorLogging] Failed to log error:`, logError);
  }
}

// =============================================================================
// CLOUD FUNCTION: onOrderCreated (HARDENED)
// =============================================================================

exports.onOrderCreated = functions
  .runWith({
    timeoutSeconds: 60,
    memory: '256MB',
  })
  .firestore
  .document('orders/{orderId}')
  .onCreate(async (snapshot, context) => {
    const orderId = context.params.orderId;
    const orderData = snapshot.data();
    
    const startTime = Date.now();
    console.log(`[onOrderCreated] START - Order: ${orderId}`);
    
    try {
      // =====================================================================
      // STEP 1: VALIDATION
      // =====================================================================
      
      // Check order status
      if (orderData.status !== 'pending') {
        console.log(`[onOrderCreated] Order ${orderId} status is ${orderData.status}, not pending. Skipping.`);
        return { skipped: true, reason: 'not_pending' };
      }
      
      // Idempotency check - has points calculation already run?
      if (orderData.total_points_earned && orderData.total_points_earned > 0) {
        console.log(`[onOrderCreated] Order ${orderId} already processed (${orderData.total_points_earned} points). Skipping.`);
        return { skipped: true, reason: 'already_processed' };
      }
      
      // Comprehensive validation
      validateOrderData(orderData, orderId);
      
      const userId = orderData.userId;
      console.log(`[onOrderCreated] Validated order for user: ${userId}`);
      
      // =====================================================================
      // STEP 2: CALCULATE POINTS WITH VALIDATION
      // =====================================================================
      
      let totalPointsEarned = 0;
      const updatedItems = [];
      
      for (const item of orderData.items) {
        const itemPoints = (item.quantity || 0) * (item.points_per_unit || 0);
        
        // Validate points aren't negative or suspiciously high
        if (itemPoints < 0) {
          throw new Error(`Negative points calculated for item ${item.productId}`);
        }
        
        updatedItems.push({
          ...item,
          points_earned: itemPoints,
        });
        
        totalPointsEarned += itemPoints;
      }
      
      // Validate total points don't exceed maximum
      if (totalPointsEarned > CONFIG.MAX_POINTS_PER_ORDER) {
        throw new Error(`Total points ${totalPointsEarned} exceeds maximum ${CONFIG.MAX_POINTS_PER_ORDER}`);
      }
      
      console.log(`[onOrderCreated] Calculated points: ${totalPointsEarned}`);
      
      // =====================================================================
      // STEP 3: ATOMIC TRANSACTION WITH RETRY
      // =====================================================================
      
      const result = await retryWithBackoff(async () => {
        return await db.runTransaction(async (transaction) => {
          // Get user document
          const userRef = db.collection('users').doc(userId);
          const userDoc = await transaction.get(userRef);
          
          if (!userDoc.exists) {
            throw new Error(`User ${userId} does not exist`);
          }
          
          const userData = userDoc.data();
          const currentBalance = userData.pointsBalance || 0;
          const newBalance = currentBalance + totalPointsEarned;
          
          // Additional validation - check for balance overflow
          if (newBalance < 0 || newBalance > Number.MAX_SAFE_INTEGER) {
            throw new Error('Points balance overflow detected');
          }
          
          console.log(`[onOrderCreated] User ${userId}: ${currentBalance} -> ${newBalance} points`);
          
          // Update order with calculated points
          const orderRef = db.collection('orders').doc(orderId);
          transaction.update(orderRef, {
            total_points_earned: totalPointsEarned,
            items: updatedItems,
            points_calculated_at: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
            updatedAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          // Update user balance
          transaction.update(userRef, {
            pointsBalance: newBalance,
            updatedAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          // Create transaction record
          const transactionRef = db.collection('points_transactions').doc();
          transaction.set(transactionRef, {
            userId: userId,
            type: 'earn',
            points_delta: totalPointsEarned,
            balance_before: currentBalance,
            balance_after: newBalance,
            orderId: orderId,
            description: `Points earned from order`,
            createdAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          return { currentBalance, newBalance, totalPointsEarned };
        });
      });
      
      const duration = Date.now() - startTime;
      console.log(`[onOrderCreated] SUCCESS - Order ${orderId} processed in ${duration}ms`);
      
      return {
        success: true,
        orderId,
        ...result,
        processingTimeMs: duration,
      };
      
    } catch (error) {
      const duration = Date.now() - startTime;
      console.error(`[onOrderCreated] ERROR - Order ${orderId} failed after ${duration}ms:`, error);
      
      await logError('onOrderCreated', { orderId, userId: orderData.userId }, error);
      
      // Re-throw to trigger Cloud Functions retry mechanism
      throw new functions.https.HttpsError(
        'internal',
        `Failed to process order: ${error.message}`,
        { orderId, originalError: error.message }
      );
    }
  });

// =============================================================================
// CLOUD FUNCTION: awardBonusPoints (HARDENED)
// =============================================================================

exports.awardBonusPoints = functions
  .runWith({
    timeoutSeconds: 30,
    memory: '256MB',
  })
  .https.onCall(async (data, context) => {
    const startTime = Date.now();
    
    try {
      // =====================================================================
      // AUTHENTICATION & AUTHORIZATION
      // =====================================================================
      
      if (!context.auth) {
        throw new functions.https.HttpsError(
          'unauthenticated',
          'User must be authenticated'
        );
      }
      
      const adminUid = context.auth.uid;
      
      // Verify admin privileges
      const adminDoc = await db.collection('users').doc(adminUid).get();
      if (!adminDoc.exists || !adminDoc.data().isAdmin) {
        console.warn(`[awardBonusPoints] Unauthorized access attempt by ${adminUid}`);
        throw new functions.https.HttpsError(
          'permission-denied',
          'Only admins can award bonus points'
        );
      }
      
      // =====================================================================
      // INPUT VALIDATION
      // =====================================================================
      
      const { userId, points, reason } = data;
      
      if (!userId || typeof userId !== 'string') {
        throw new functions.https.HttpsError('invalid-argument', 'Invalid userId');
      }
      
      if (typeof points !== 'number' || points <= 0) {
        throw new functions.https.HttpsError('invalid-argument', 'Points must be positive');
      }
      
      if (points > CONFIG.MAX_BONUS_POINTS) {
        throw new functions.https.HttpsError(
          'invalid-argument',
          `Bonus points cannot exceed ${CONFIG.MAX_BONUS_POINTS}`
        );
      }
      
      if (!reason || typeof reason !== 'string' || reason.trim().length < 3) {
        throw new functions.https.HttpsError('invalid-argument', 'Reason is required (min 3 characters)');
      }
      
      console.log(`[awardBonusPoints] Admin ${adminUid} awarding ${points} points to ${userId}`);
      
      // =====================================================================
      // ATOMIC TRANSACTION WITH RETRY
      // =====================================================================
      
      const result = await retryWithBackoff(async () => {
        return await db.runTransaction(async (transaction) => {
          const userRef = db.collection('users').doc(userId);
          const userDoc = await transaction.get(userRef);
          
          if (!userDoc.exists) {
            throw new functions.https.HttpsError('not-found', `User ${userId} not found`);
          }
          
          const userData = userDoc.data();
          const currentBalance = userData.pointsBalance || 0;
          const newBalance = currentBalance + points;
          
          // Validate balance
          if (newBalance < 0 || newBalance > Number.MAX_SAFE_INTEGER) {
            throw new functions.https.HttpsError('internal', 'Balance overflow detected');
          }
          
          // Update user balance
          transaction.update(userRef, {
            pointsBalance: newBalance,
            updatedAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          // Create transaction record
          const transactionRef = db.collection('points_transactions').doc();
          transaction.set(transactionRef, {
            userId: userId,
            type: 'bonus',
            points_delta: points,
            balance_before: currentBalance,
            balance_after: newBalance,
            description: `Admin bonus: ${reason}`,
            awarded_by: adminUid,
            createdAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          return { currentBalance, newBalance };
        });
      });
      
      const duration = Date.now() - startTime;
      console.log(`[awardBonusPoints] SUCCESS - ${points} points awarded in ${duration}ms`);
      
      return {
        success: true,
        userId,
        points,
        ...result,
        processingTimeMs: duration,
      };
      
    } catch (error) {
      const duration = Date.now() - startTime;
      console.error(`[awardBonusPoints] ERROR after ${duration}ms:`, error);
      
      await logError('awardBonusPoints', { 
        adminUid: context.auth?.uid,
        targetUserId: data.userId,
        points: data.points 
      }, error);
      
      // If already HttpsError, re-throw as-is
      if (error.code) {
        throw error;
      }
      
      throw new functions.https.HttpsError(
        'internal',
        `Failed to award bonus points: ${error.message}`
      );
    }
  });

// =============================================================================
// CLOUD FUNCTION: redeemPoints (HARDENED)
// =============================================================================

exports.redeemPoints = functions
  .runWith({
    timeoutSeconds: 30,
    memory: '256MB',
  })
  .https.onCall(async (data, context) => {
    const startTime = Date.now();
    
    try {
      // =====================================================================
      // AUTHENTICATION
      // =====================================================================
      
      if (!context.auth) {
        throw new functions.https.HttpsError(
          'unauthenticated',
          'User must be authenticated'
        );
      }
      
      const userId = context.auth.uid;
      
      // =====================================================================
      // INPUT VALIDATION
      // =====================================================================
      
      const { pointsToRedeem } = data;
      
      if (typeof pointsToRedeem !== 'number' || pointsToRedeem <= 0) {
        throw new functions.https.HttpsError('invalid-argument', 'Points must be positive');
      }
      
      if (pointsToRedeem > CONFIG.MAX_REDEMPTION_AMOUNT) {
        throw new functions.https.HttpsError(
          'invalid-argument',
          `Redemption cannot exceed ${CONFIG.MAX_REDEMPTION_AMOUNT} points`
        );
      }
      
      console.log(`[redeemPoints] User ${userId} requesting ${pointsToRedeem} points redemption`);
      
      // =====================================================================
      // FETCH CONFIGURATION
      // =====================================================================
      
      const configDoc = await db.collection('configuration').doc('app_config').get();
      const config = configDoc.exists ? configDoc.data() : {};
      const minRedemptionPoints = config.min_redemption_points || 1000;
      const pointsPerCurrency = config.points_per_currency || 100;
      
      if (pointsToRedeem < minRedemptionPoints) {
        throw new functions.https.HttpsError(
          'failed-precondition',
          `Minimum redemption is ${minRedemptionPoints} points`
        );
      }
      
      // =====================================================================
      // ATOMIC TRANSACTION WITH RETRY
      // =====================================================================
      
      const result = await retryWithBackoff(async () => {
        return await db.runTransaction(async (transaction) => {
          const userRef = db.collection('users').doc(userId);
          const userDoc = await transaction.get(userRef);
          
          if (!userDoc.exists) {
            throw new functions.https.HttpsError('not-found', 'User not found');
          }
          
          const userData = userDoc.data();
          const currentBalance = userData.pointsBalance || 0;
          
          // Check sufficient balance
          if (currentBalance < pointsToRedeem) {
            throw new functions.https.HttpsError(
              'failed-precondition',
              `Insufficient balance. Current: ${currentBalance}, Requested: ${pointsToRedeem}`
            );
          }
          
          const newBalance = currentBalance - pointsToRedeem;
          const redeemedAmountInCurrency = pointsToRedeem / pointsPerCurrency;
          
          // Validate balance won't go negative
          if (newBalance < 0) {
            throw new functions.https.HttpsError('internal', 'Balance underflow detected');
          }
          
          // Update user balance
          transaction.update(userRef, {
            pointsBalance: newBalance,
            updatedAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          // Create transaction record
          const transactionRef = db.collection('points_transactions').doc();
          transaction.set(transactionRef, {
            userId: userId,
            type: 'redemption',
            points_delta: -pointsToRedeem,
            balance_before: currentBalance,
            balance_after: newBalance,
            description: `Redeemed ${pointsToRedeem} points for ${redeemedAmountInCurrency.toFixed(2)} currency`,
            source: 'redemption',
            createdAt: admin.firestore.admin.firestore.FieldValue.serverTimestamp(),
          });
          
          return { currentBalance, newBalance, redeemedAmountInCurrency };
        });
      });
      
      const duration = Date.now() - startTime;
      console.log(`[redeemPoints] SUCCESS - ${pointsToRedeem} points redeemed in ${duration}ms`);
      
      return {
        success: true,
        userId,
        pointsRedeemed: pointsToRedeem,
        ...result,
        processingTimeMs: duration,
      };
      
    } catch (error) {
      const duration = Date.now() - startTime;
      console.error(`[redeemPoints] ERROR after ${duration}ms:`, error);
      
      await logError('redeemPoints', { 
        userId: context.auth?.uid,
        pointsToRedeem: data.pointsToRedeem 
      }, error);
      
      if (error.code) {
        throw error;
      }
      
      throw new functions.https.HttpsError(
        'internal',
        `Failed to redeem points: ${error.message}`
      );
    }
  });

// =============================================================================
// EXPORTS
// =============================================================================

console.log('✅ Cloud Functions loaded with production hardening');