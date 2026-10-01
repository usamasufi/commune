const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.onNewMessage = onDocumentCreated(
  {
    document: 'conversations/{cid}/messages/{mid}',
    region: 'us-central1', // <-- apne Firestore region se match karo
  },
  async (event) => {
    const msg = event.data?.data();
    if (!msg) return;

    const db = getFirestore();
    const conv = (await db.doc(`conversations/${event.params.cid}`).get()).data();
    const peer = conv?.participantsNumbers?.find((n) => n !== msg.sender);
    if (!peer) return; // apne aap se chat

    const phoneDoc = await db.doc(`phoneNumbers/${peer}`).get();
    if (!phoneDoc.exists) return;

    const uid = phoneDoc.data().uid;
    const token = (await db.doc(`users/${uid}`).get()).data()?.fcmToken;
    if (!token) return;

    const title = conv.profileNames?.[msg.sender] ?? `+${msg.sender}`;
    try {
      await getMessaging().send({
        token,
        notification: { title, body: String(msg.text).slice(0, 200) },
        data: { peer: msg.sender },
      });
    } catch (e) {
      // Token expire ho gaya (logout/uninstall) to saaf kar do
      if (e.code === 'messaging/registration-token-not-registered') {
        await db.doc(`users/${uid}`).update({ fcmToken: FieldValue.delete() });
      }
    }
  }
);