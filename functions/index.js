const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

// 1. Weekly Leaderboard Reset (Runs every Sunday at Midnight)
exports.resetWeeklyLeaderboard = functions.pubsub.schedule("0 0 * * 0")
  .timeZone("UTC")
  .onRun(async (context) => {
    console.log("Starting weekly leaderboard reset...");
    const usersSnapshot = await db.collection("users").get();
    
    const batch = db.batch();
    usersSnapshot.forEach((doc) => {
      // Create a subcollection record for historical reference if needed
      const userRef = db.collection("users").doc(doc.id);
      
      // We could store past week XP here, but for now we just reset the weeklyXP field
      // (Assuming the flutter app has a 'weeklyXP' field to track this)
      batch.update(userRef, {
        weeklyXP: 0,
        lastWeeklyReset: admin.firestore.FieldValue.serverTimestamp()
      });
    });

    await batch.commit();
    console.log("Weekly leaderboard reset successfully for " + usersSnapshot.size + " users.");
  });

// 2. Focus Session Notification Trigger
exports.onFocusSessionComplete = functions.firestore
  .document("focus_sessions/{sessionId}")
  .onCreate(async (snap, context) => {
    const sessionData = snap.data();
    
    if (sessionData.completed && sessionData.xpEarned > 0) {
      const userId = sessionData.userId;
      
      // Fetch user to get FCM Token
      const userDoc = await db.collection("users").doc(userId).get();
      if (!userDoc.exists) return;
      
      const fcmToken = userDoc.data().fcmToken;
      if (!fcmToken) return;

      const payload = {
        notification: {
          title: "Session Complete! 🎉",
          body: `You just earned \${sessionData.xpEarned} XP! Keep up the great focus.`
        },
        token: fcmToken
      };

      try {
        await admin.messaging().send(payload);
        console.log("Sent notification to " + userId);
      } catch (e) {
        console.error("Error sending FCM:", e);
      }
    }
  });
