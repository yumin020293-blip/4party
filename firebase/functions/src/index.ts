import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

// Initialize Firebase Admin SDK
admin.initializeApp();

// Export Cloud Functions
export const helloWorld = functions.https.onRequest((request, response) => {
  functions.logger.info("Hello logs!", {structuredData: true});
  response.send("Hello from Firebase!");
});

// Party notification when status changes
export const onPartyStatusChange = functions.firestore
  .document('parties/{partyId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data();
    const after = change.after.data();
    const partyId = context.params.partyId;

    // Check if status changed
    if (before.status !== after.status) {
      functions.logger.info(`Party ${partyId} status changed from ${before.status} to ${after.status}`);
      
      // Send notifications to all participants
      const participants = after.currentParticipants || [];
      
      for (const userId of participants) {
        try {
          // Get user's FCM token
          const userDoc = await admin.firestore().collection('users').doc(userId).get();
          const userData = userDoc.data();
          
          if (userData && userData.fcmToken) {
            const message = {
              token: userData.fcmToken,
              notification: {
                title: '파티 상태 변경',
                body: `파티 상태가 "${after.status}"로 변경되었습니다.`
              },
              data: {
                partyId: partyId,
                status: after.status,
                type: 'party_status_change'
              }
            };

            await admin.messaging().send(message);
            functions.logger.info(`Notification sent to user ${userId}`);
          }
        } catch (error) {
          functions.logger.error(`Error sending notification to user ${userId}:`, error);
        }
      }
    }
  });

// Clean up expired parties
export const cleanupExpiredParties = functions.pubsub
  .schedule('every 1 hours')
  .onRun(async (context) => {
    const now = admin.firestore.Timestamp.now();
    const expiredTime = new admin.firestore.Timestamp(now.seconds - 24 * 60 * 60, now.nanoseconds); // 24 hours ago

    const expiredParties = await admin.firestore()
      .collection('parties')
      .where('departureTime', '<', expiredTime)
      .where('status', 'in', ['recruiting', 'confirmed'])
      .get();

    const batch = admin.firestore().batch();
    
    expiredParties.docs.forEach(doc => {
      batch.update(doc.ref, {
        status: 'expired',
        updatedAt: admin.firestore.FieldValue.serverTimestamp()
      });
    });

    await batch.commit();
    functions.logger.info(`Cleaned up ${expiredParties.size} expired parties`);
  });
