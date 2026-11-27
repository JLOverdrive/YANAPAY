const assert = require('node:assert/strict');
const test = require('node:test');
const admin = require('firebase-admin');

const {
  AVAILABLE,
  DONOR_SOURCE,
  PENDING,
  PREPAID,
  eventForCreate,
  eventForUpdate,
  handlePublicationCreate,
  handlePublicationUpdate,
} = require('../notification_handlers');

if (!admin.apps.length) {
  admin.initializeApp({ projectId: 'yanapay-268bf' });
}

const db = admin.firestore();

function snapshot(id, data) {
  return db.collection('publications').doc(id).get();
}

function prepaid(overrides = {}) {
  return {
    kind: PREPAID,
    source: DONOR_SOURCE,
    authorUid: 'donor-1',
    merchantUid: 'merchant-1',
    status: PENDING,
    ...overrides,
  };
}

async function waitForNotification(id, timeoutMs = 8000) {
  const started = Date.now();
  while (Date.now() - started < timeoutMs) {
    const result = await db.collection('notifications').doc(id).get();
    if (result.exists) return result.data();
    await new Promise((resolve) => setTimeout(resolve, 150));
  }
  throw new Error(`Notification ${id} was not created in time`);
}

test('creates one merchant notification for a donor prepaid contribution', async () => {
  const publicationId = `create-${Date.now()}`;
  const event = eventForCreate(prepaid());
  assert.equal(event.recipientUid, 'merchant-1');
  const publication = await db.collection('publications').doc(publicationId).set(prepaid());

  await handlePublicationCreate(await snapshot(publicationId, publication));
  await handlePublicationCreate(await snapshot(publicationId, publication));
  const notification = await waitForNotification(`prepaid_${publicationId}_prepaid_pending`);
  const matches = await db.collection('notifications')
    .where('publicationId', '==', publicationId)
    .get();

  assert.equal(notification.recipientUid, 'merchant-1');
  assert.equal(notification.read, false);
  assert.equal(matches.size, 1);
});

test('notifies donor only for pending to available transition', async () => {
  const before = prepaid();
  const after = prepaid({ status: AVAILABLE, confirmedByUid: 'merchant-1' });
  const event = eventForUpdate(before, after);
  assert.equal(event.recipientUid, 'donor-1');
  assert.equal(event.eventType, 'prepaid_confirmed');
  assert.equal(eventForUpdate(after, after), null);
});

test('Firestore update trigger creates the confirmation notification', async () => {
  const publicationId = `confirm-trigger-${Date.now()}`;
  const reference = db.collection('publications').doc(publicationId);
  await reference.set(prepaid());
  const before = await reference.get();

  await reference.update({
    status: AVAILABLE,
    confirmedByUid: 'merchant-1',
  });
  const after = await reference.get();
  await handlePublicationUpdate({ before, after });
  const notification = await waitForNotification(
    `prepaid_${publicationId}_prepaid_confirmed`,
  );
  assert.equal(notification.recipientUid, 'donor-1');
});

test('ignores discounts, direct donations and irrelevant status changes', () => {
  assert.equal(eventForCreate(prepaid({ kind: 'discount' })), null);
  assert.equal(eventForCreate(prepaid({ source: 'donor_registered', status: AVAILABLE })), null);
  assert.equal(eventForUpdate(prepaid(), prepaid({ status: 'exhausted' })), null);
  assert.equal(eventForUpdate(prepaid(), prepaid({ status: 'cancelled' })), null);
});

test.after(async () => {
  await admin.app().delete();
});
