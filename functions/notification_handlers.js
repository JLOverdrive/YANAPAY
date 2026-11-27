const admin = require('firebase-admin');
const { FieldValue } = require('firebase-admin/firestore');

const db = () => admin.firestore();

const PREPAID = 'prepaid_supplies';
const DONOR_SOURCE = 'donor_registered';
const PENDING = 'pending';
const AVAILABLE = 'available';

function notificationId(publicationId, eventType) {
  return `prepaid_${publicationId}_${eventType}`;
}

function isDonorPrepaid(data) {
  return data
    && data.kind === PREPAID
    && data.source === DONOR_SOURCE
    && typeof data.authorUid === 'string'
    && data.authorUid.length > 0
    && typeof data.merchantUid === 'string'
    && data.merchantUid.length > 0;
}

function eventForCreate(data) {
  return isDonorPrepaid(data) && data.status === PENDING
    ? {
        eventType: 'prepaid_pending',
        recipientUid: data.merchantUid,
        title: 'Nuevos víveres prepagados',
        message: 'Tienes nuevos víveres prepagados pendientes de confirmación.',
      }
    : null;
}

function eventForUpdate(before, after) {
  if (!isDonorPrepaid(after) || before.status === after.status) return null;

  if (
    before.status === PENDING
    && after.status === AVAILABLE
    && after.confirmedByUid === after.merchantUid
  ) {
    return {
      eventType: 'prepaid_confirmed',
      recipientUid: after.authorUid,
      title: 'Víveres prepagados confirmados',
      message: 'Tus víveres prepagados fueron confirmados.',
    };
  }

  return null;
}

async function createNotification(publicationId, event) {
  if (!event || !event.recipientUid) return false;

  const reference = db()
    .collection('notifications')
    .doc(notificationId(publicationId, event.eventType));
  try {
    await reference.create({
      recipientUid: event.recipientUid,
      type: event.eventType,
      title: event.title,
      message: event.message,
      publicationId,
      read: false,
      createdAt: FieldValue.serverTimestamp(),
    });
    return true;
  } catch (error) {
    if (error.code === 6 || error.code === 'already-exists') return false;
    throw error;
  }
}

async function handlePublicationCreate(snapshot) {
  const event = eventForCreate(snapshot.data());
  return createNotification(snapshot.id, event);
}

async function handlePublicationUpdate(change) {
  const event = eventForUpdate(change.before.data(), change.after.data());
  return createNotification(change.after.id, event);
}

module.exports = {
  AVAILABLE,
  DONOR_SOURCE,
  PENDING,
  PREPAID,
  createNotification,
  eventForCreate,
  eventForUpdate,
  handlePublicationCreate,
  handlePublicationUpdate,
  notificationId,
};
