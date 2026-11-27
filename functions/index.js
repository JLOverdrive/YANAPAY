const admin = require('firebase-admin');
const functions = require('firebase-functions/v1');

admin.initializeApp();

const {
  handlePublicationCreate,
  handlePublicationUpdate,
} = require('./notification_handlers');

exports.notifyMerchantOnPrepaidCreated = functions.firestore
  .document('publications/{publicationId}')
  .onCreate(handlePublicationCreate);

exports.notifyDonorOnPrepaidStatusChanged = functions.firestore
  .document('publications/{publicationId}')
  .onUpdate(handlePublicationUpdate);
