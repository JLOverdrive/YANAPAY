const assert = require('node:assert/strict');
const test = require('node:test');
const admin = require('firebase-admin');

if (!admin.apps.length) {
  admin.initializeApp({ projectId: 'yanapay-268bf' });
}

const db = admin.firestore();

function trace(message) {
  console.log(`[INTEGRATION TRACE] ${message}`);
}

function prepaid(overrides = {}) {
  return {
    kind: 'prepaid_supplies',
    source: 'donor_registered',
    authorUid: 'donor-integration',
    merchantUid: 'merchant-integration',
    status: 'pending',
    ...overrides,
  };
}

async function waitForNotification(id, timeoutMs = 30000) {
  const started = Date.now();
  while (Date.now() - started < timeoutMs) {
    const read = db.collection('notifications').doc(id).get();
    const snapshot = await Promise.race([
      read,
      new Promise((_, reject) =>
        setTimeout(() => reject(new Error(`Firestore read timed out for ${id}`)), 3000),
      ),
    ]);
    if (snapshot.exists) return snapshot.data();
    await new Promise((resolve) => setTimeout(resolve, 200));
  }
  throw new Error(`Notification ${id} was not created in time`);
}

async function notificationCount(publicationId) {
  const snapshot = await db
    .collection('notifications')
    .where('publicationId', '==', publicationId)
    .get();
  return snapshot.size;
}

test('real emulator trigger covers pending, confirmation and idempotency', async () => {
  trace(`FIRESTORE_EMULATOR_HOST=${process.env.FIRESTORE_EMULATOR_HOST || 'missing'}`);
  const pendingId = `integration-pending-${Date.now()}`;
  const confirmationId = `integration-confirm-${Date.now()}`;

  trace('creating pending publication');
  await db.collection('publications').doc(pendingId).create(prepaid());
  trace('waiting for merchant pending notification');
  const pending = await waitForNotification(
    `prepaid_${pendingId}_prepaid_pending`,
  );
  trace('merchant pending notification received');
  assert.equal(pending.recipientUid, 'merchant-integration');
  assert.equal(await notificationCount(pendingId), 1);

  const confirmation = db.collection('publications').doc(confirmationId);
  trace('creating confirmation publication');
  await confirmation.create(prepaid());
  trace('waiting for confirmation pending notification');
  await waitForNotification(`prepaid_${confirmationId}_prepaid_pending`);
  trace('confirmation pending notification received');
  trace('updating publication to available');
  await confirmation.update({
    status: 'available',
    confirmedByUid: 'merchant-integration',
  });
  trace('waiting for donor confirmation notification');
  const confirmed = await waitForNotification(
    `prepaid_${confirmationId}_prepaid_confirmed`,
  );
  trace('donor confirmation notification received');
  assert.equal(confirmed.recipientUid, 'donor-integration');
  assert.equal(await notificationCount(confirmationId), 2);

  trace('checking idempotency');
  await confirmation.update({ status: 'available' });
  assert.equal(await notificationCount(confirmationId), 2);
  trace('integration assertions complete');
});

test.after(async () => {
  trace('cleanup started');
  await admin.app().delete();
  trace('cleanup complete');
});
