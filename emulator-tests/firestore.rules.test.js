const test = require('node:test');
const assert = require('node:assert/strict');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
} = require('firebase/firestore');

const PROJECT_ID = 'yanapay-268bf';
let testEnv;

const merchantUid = 'merchant-uid';
const newMerchantUid = 'new-merchant-uid';
const donorUid = 'donor-uid';
const otherMerchantUid = 'other-merchant-uid';
const beneficiaryUid = 'beneficiary-uid';
const publicationId = 'prepaid-publication';

function userProfile(uid, role, status = 'active') {
  return {
    name: uid,
    email: `${uid}@example.test`,
    role,
    status,
  };
}

async function seedData() {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await Promise.all([
      setDoc(doc(db, 'users', merchantUid),
        userProfile(merchantUid, 'comerciante')),
      setDoc(doc(db, 'users', newMerchantUid),
        userProfile(newMerchantUid, 'comerciante')),
      setDoc(doc(db, 'users', donorUid),
        userProfile(donorUid, 'ciudadano_solidario')),
      setDoc(doc(db, 'users', otherMerchantUid),
        userProfile(otherMerchantUid, 'comerciante')),
      setDoc(doc(db, 'users', beneficiaryUid),
        userProfile(beneficiaryUid, 'persona_interesada')),
      setDoc(doc(db, 'merchant_profiles', merchantUid), {
        merchantUid,
        establishmentName: 'Comercio de prueba',
        community: 'Sisid',
        address: 'Centro comunitario de Sisid',
        hasLocation: true,
        latitude: -2.75,
        longitude: -78.92,
        isEnabled: true,
      }),
      setDoc(doc(db, 'merchant_profiles', otherMerchantUid), {
        merchantUid: otherMerchantUid,
        establishmentName: 'Otro comercio',
        community: 'Sisid',
        address: 'Otra referencia',
        hasLocation: true,
        latitude: -2.76,
        longitude: -78.93,
        isEnabled: true,
      }),
      setDoc(doc(db, 'merchant_profiles', 'legacy-directory-id'), {
        merchantUid: otherMerchantUid,
        establishmentName: 'Comercio legado',
        community: 'Sisid',
        address: 'Referencia legada',
        isEnabled: true,
        latitude: -2.78,
        longitude: -78.95,
      }),
      setDoc(doc(db, 'notifications', 'donor-notification'), {
        recipientUid: donorUid,
        title: 'Aporte confirmado',
        message: 'Tu aporte fue confirmado.',
        read: false,
        createdAt: new Date(),
      }),
    ]);
  });
}

function publication(status = 'pending') {
  return {
    kind: 'prepaid_supplies',
    source: 'donor_registered',
    authorUid: donorUid,
    authorName: 'Donante de prueba',
    merchantUid,
    merchantName: 'Comercio de prueba',
    title: 'Canasta de prueba',
    products: 'Papas y tomate',
    quantityInitial: 1,
    quantityAvailable: 1,
    description: 'Aporte de prueba',
    locationLabel: 'Centro comunitario de Sisid',
    latitude: -2.75,
    longitude: -78.92,
    status,
    history: [],
    createdAt: new Date(),
    updatedAt: new Date(),
  };
}

test.before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: { rules: require('node:fs').readFileSync('../firestore.rules', 'utf8') },
  });
  await testEnv.clearFirestore();
  await seedData();
});

test.after(async () => {
  await testEnv.cleanup();
});

test('merchant can create only its own enabled directory profile', async () => {
  const db = testEnv.authenticatedContext(newMerchantUid).firestore();
  await assertSucceeds(setDoc(doc(db, 'merchant_profiles', newMerchantUid), {
    merchantUid: newMerchantUid,
    establishmentName: 'Nuevo comercio',
    community: 'Sisid',
    address: 'Referencia de prueba',
    hasLocation: true,
    latitude: -2.77,
    longitude: -78.94,
    isEnabled: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  }));

  await assertFails(setDoc(doc(db, 'merchant_profiles', otherMerchantUid), {
    merchantUid: otherMerchantUid,
    establishmentName: 'Suplantación',
    community: 'Sisid',
    isEnabled: true,
    createdAt: new Date(),
    updatedAt: new Date(),
  }));
});

test('donor can read enabled directory but cannot enumerate private users', async () => {
  const db = testEnv.authenticatedContext(donorUid).firestore();
  await assertSucceeds(getDoc(doc(db, 'merchant_profiles', merchantUid)));
  const directory = await assertSucceeds(
    db.collection('merchant_profiles').where('isEnabled', '==', true).get(),
  );
  assert.ok(directory.docs.some((item) => item.id === 'legacy-directory-id'));
  const legacyLookup = await assertSucceeds(
    db
      .collection('merchant_profiles')
      .where('merchantUid', '==', otherMerchantUid)
      .where('isEnabled', '==', true)
      .limit(1)
      .get(),
  );
  assert.ok(
    legacyLookup.docs.some((item) => item.id === 'legacy-directory-id'),
  );
  await assertFails(getDoc(doc(db, 'users', merchantUid)));
});

test('merchant can update a legacy profile linked by merchantUid', async () => {
  const db = testEnv.authenticatedContext(otherMerchantUid).firestore();
  await assertSucceeds(updateDoc(doc(db, 'merchant_profiles', 'legacy-directory-id'), {
    address: 'Nueva referencia legada',
    updatedAt: new Date(),
  }));
});

test('donor creates pending contribution; donor cannot confirm it', async () => {
  const db = testEnv.authenticatedContext(donorUid).firestore();
  const reference = doc(db, 'publications', publicationId);
  await assertSucceeds(setDoc(reference, publication()));
  await assertFails(updateDoc(reference, {
    status: 'available',
    confirmedByUid: donorUid,
    confirmedAt: new Date(),
    updatedAt: new Date(),
  }));
});

test('linked merchant can confirm and exhaust; unrelated merchant cannot', async () => {
  const otherDb = testEnv.authenticatedContext(otherMerchantUid).firestore();
  const reference = doc(otherDb, 'publications', publicationId);
  await assertFails(updateDoc(reference, {
    status: 'available',
    confirmedByUid: otherMerchantUid,
    confirmedAt: new Date(),
    updatedAt: new Date(),
  }));

  const merchantDb = testEnv.authenticatedContext(merchantUid).firestore();
  const merchantReference = doc(merchantDb, 'publications', publicationId);
  await assertSucceeds(updateDoc(merchantReference, {
    status: 'available',
    confirmedByUid: merchantUid,
    confirmedAt: new Date(),
    updatedAt: new Date(),
  }));
  await assertSucceeds(updateDoc(merchantReference, {
    status: 'exhausted',
    quantityAvailable: 0,
    exhaustedAt: new Date(),
    updatedAt: new Date(),
  }));
});

test('donor or linked merchant can cancel only a pending prepaid contribution', async () => {
  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  const donorReference = doc(donorDb, 'publications', 'donor-cancelled-prepaid');
  await assertSucceeds(setDoc(donorReference, publication()));
  await assertSucceeds(updateDoc(donorReference, {
    status: 'cancelled',
    cancelledByUid: donorUid,
    cancelledAt: new Date(),
    updatedAt: new Date(),
  }));

  const merchantReference = doc(
    donorDb,
    'publications',
    'merchant-cancelled-prepaid',
  );
  await assertSucceeds(setDoc(merchantReference, publication()));
  const merchantDb = testEnv.authenticatedContext(merchantUid).firestore();
  const merchantUpdateReference = doc(
    merchantDb,
    'publications',
    'merchant-cancelled-prepaid',
  );
  await assertSucceeds(updateDoc(merchantUpdateReference, {
    status: 'cancelled',
    cancelledByUid: merchantUid,
    cancelledAt: new Date(),
    updatedAt: new Date(),
  }));

  await assertFails(updateDoc(merchantUpdateReference, {
    status: 'available',
    confirmedByUid: merchantUid,
    confirmedAt: new Date(),
    updatedAt: new Date(),
  }));
});

test('beneficiary and unrelated users cannot cancel a pending contribution', async () => {
  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  const reference = doc(donorDb, 'publications', 'protected-cancelled-prepaid');
  await assertSucceeds(setDoc(reference, publication()));

  const beneficiaryDb = testEnv.authenticatedContext(beneficiaryUid).firestore();
  await assertFails(updateDoc(
    doc(beneficiaryDb, 'publications', 'protected-cancelled-prepaid'),
    {
      status: 'cancelled',
      cancelledByUid: beneficiaryUid,
      cancelledAt: new Date(),
      updatedAt: new Date(),
    },
  ));

  const otherMerchantDb = testEnv.authenticatedContext(otherMerchantUid).firestore();
  await assertFails(updateDoc(
    doc(otherMerchantDb, 'publications', 'protected-cancelled-prepaid'),
    {
      status: 'cancelled',
      cancelledByUid: otherMerchantUid,
      cancelledAt: new Date(),
      updatedAt: new Date(),
    },
  ));
});

test('beneficiary cannot create or update publications', async () => {
  const db = testEnv.authenticatedContext(beneficiaryUid).firestore();
  await assertFails(setDoc(doc(db, 'publications', 'beneficiary-publication'),
    publication()));
});

test('donor can create a private problem report, but another user cannot read it', async () => {
  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  const report = doc(donorDb, 'publications', publicationId,
    'problem_reports', donorUid);
  await assertSucceeds(setDoc(report, {
    reporterUid: donorUid,
    reporterName: 'Donante de prueba',
    message: 'Problema de prueba',
    status: 'open',
    createdAt: new Date(),
  }));

  const otherDb = testEnv.authenticatedContext(otherMerchantUid).firestore();
  await assertFails(getDoc(doc(otherDb, 'publications', publicationId,
    'problem_reports', donorUid)));
});

test('merchant can create a discount and donor can create a direct donation', async () => {
  const merchantDb = testEnv.authenticatedContext(merchantUid).firestore();
  await assertSucceeds(setDoc(doc(merchantDb, 'publications', 'discount-publication'), {
    ...publication('available'),
    kind: 'discount',
    source: 'merchant_declared',
    authorUid: merchantUid,
    authorName: 'Comerciante de prueba',
    originalPrice: 3.5,
    discountPrice: 2.5,
    discountPercent: 28.5714,
  }));

  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  await assertSucceeds(setDoc(doc(donorDb, 'publications', 'direct-donation'), {
    ...publication('available'),
    kind: 'direct_donation',
    source: 'donor_registered',
    authorUid: donorUid,
    merchantUid: '',
    merchantName: '',
  }));
});

test('direct donation owner can mark it exhausted, but another role cannot', async () => {
  const merchantDb = testEnv.authenticatedContext(merchantUid).firestore();
  const reference = doc(merchantDb, 'publications', 'direct-donation');
  await assertFails(updateDoc(reference, {
    status: 'exhausted',
    quantityAvailable: 0,
    exhaustedAt: new Date(),
    updatedAt: new Date(),
  }));

  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  await assertSucceeds(updateDoc(doc(donorDb, 'publications', 'direct-donation'), {
    status: 'exhausted',
    quantityAvailable: 0,
    exhaustedAt: new Date(),
    updatedAt: new Date(),
  }));
});

test('recipient can read and mark a notification, but cannot fabricate one', async () => {
  const donorDb = testEnv.authenticatedContext(donorUid).firestore();
  await assertSucceeds(getDoc(doc(donorDb, 'notifications', 'donor-notification')));
  await assertSucceeds(updateDoc(doc(donorDb, 'notifications', 'donor-notification'), {
    read: true,
  }));
  await assertFails(setDoc(doc(donorDb, 'notifications', 'fake-notification'), {
    recipientUid: donorUid,
    title: 'Falsa',
    message: 'No debe crearse',
    read: false,
    createdAt: new Date(),
  }));
});
