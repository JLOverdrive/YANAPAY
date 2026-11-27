const assert = require('node:assert/strict');
const admin = require('firebase-admin');

const projectId = process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT;
const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST;
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;

function requireLocalEmulators() {
  assert.ok(
    firestoreHost && /^(127\.0\.0\.1|localhost):\d+$/.test(firestoreHost),
    'FIRESTORE_EMULATOR_HOST debe apuntar a localhost antes de ejecutar el seed.',
  );
  assert.ok(
    authHost && /^(127\.0\.0\.1|localhost):\d+$/.test(authHost),
    'FIREBASE_AUTH_EMULATOR_HOST debe apuntar a localhost antes de ejecutar el seed.',
  );
  assert.ok(
    projectId && projectId.length > 0,
    'GCLOUD_PROJECT debe estar definido para el emulador.',
  );
}

async function getOrCreateUser(auth, email, password, displayName) {
  try {
    return await auth.getUserByEmail(email);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') throw error;
    return auth.createUser({email, password, displayName});
  }
}

async function main() {
  requireLocalEmulators();
  admin.initializeApp({projectId});

  const auth = admin.auth();
  const firestore = admin.firestore();
  const password = 'YanapayDemo2026!';
  const accounts = [
    {
      key: 'merchant',
      email: 'merchant.demo@yanapay.test',
      name: 'Comerciante Demo',
      role: 'comerciante',
    },
    {
      key: 'donor',
      email: 'donor.demo@yanapay.test',
      name: 'Ciudadano Solidario Demo',
      role: 'ciudadano_solidario',
    },
    {
      key: 'interested',
      email: 'interested.demo@yanapay.test',
      name: 'Persona Interesada Demo',
      role: 'persona_interesada',
    },
  ];

  const users = {};
  for (const account of accounts) {
    users[account.key] = await getOrCreateUser(
      auth,
      account.email,
      password,
      account.name,
    );
  }

  const now = admin.firestore.FieldValue.serverTimestamp();
  const batch = firestore.batch();
  for (const account of accounts) {
    const user = users[account.key];
    batch.set(firestore.collection('users').doc(user.uid), {
      name: account.name,
      email: account.email,
      role: account.role,
      status: 'active',
      createdAt: now,
    }, {merge: true});
  }

  const merchant = users.merchant;
  batch.set(firestore.collection('merchant_profiles').doc(merchant.uid), {
    merchantUid: merchant.uid,
    establishmentName: 'Tienda Demo Sisid',
    community: 'Sisid',
    address: 'Comercio de prueba del emulador',
    hasLocation: true,
    latitude: -2.5375284,
    longitude: -78.8943428,
    isEnabled: true,
    createdAt: now,
    updatedAt: now,
  }, {merge: true});

  await batch.commit();
  console.log(JSON.stringify({
    projectId,
    emulatorOnly: true,
    merchant: {uid: merchant.uid, email: accounts[0].email},
    donor: {uid: users.donor.uid, email: accounts[1].email},
    interested: {uid: users.interested.uid, email: accounts[2].email},
    password,
    merchantProfile: 'merchant_profiles/' + merchant.uid,
    cloudinary: 'not used',
    worker: 'not used',
  }, null, 2));

  await admin.app().delete();
}

main().catch(async (error) => {
  console.error(error.message);
  if (admin.apps.length) await admin.app().delete();
  process.exitCode = 1;
});
