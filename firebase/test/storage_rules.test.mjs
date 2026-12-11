import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, setDoc, setLogLevel, Timestamp } from 'firebase/firestore';
import {
  deleteObject,
  getBytes,
  getMetadata,
  listAll,
  ref,
  updateMetadata,
  uploadBytes,
} from 'firebase/storage';

const PROJECT_ID = 'demo-gu-teknofest';
const ADMIN_UID = 'admin1';
const USER_UID = 'user1';
const FIXED_TIME = Timestamp.fromMillis(1_700_000_000_000);

// packages/tf_data/lib/src/constants/limits.dart → Limits.imageMaxBytes
const IMAGE_MAX_BYTES = 5 * 1024 * 1024;

// StoragePaths.newFileName şemasında geçerli adlar (uzantı → içerik türü).
const NAME_STEM = '20261201T120000Z_0123456789abcdef';
const VALID_NAME = `${NAME_STEM}.jpg`;
const TYPES = [
  { ext: 'jpg', contentType: 'image/jpeg' },
  { ext: 'png', contentType: 'image/png' },
  { ext: 'webp', contentType: 'image/webp' },
];

// Beş kök ve her birinde örnek bir kimlik (StoragePaths).
const ROOTS = ['club/main', 'projects/p1', 'events/e1', 'members/m1', 'gallery/g1'];

let testEnv;

function guestStorage() {
  return testEnv.unauthenticatedContext().storage();
}

function userStorage() {
  return testEnv.authenticatedContext(USER_UID).storage();
}

function adminStorage() {
  return testEnv.authenticatedContext(ADMIN_UID).storage();
}

function bytes(n = 16) {
  return new Uint8Array(n);
}

function upload(storage, path, { size = 16, contentType = 'image/jpeg' } = {}) {
  return uploadBytes(ref(storage, path), bytes(size), { contentType });
}

// testEnv.clearStorage() yalnız kök düzeyindeki nesneleri siler (listAll özyinelemeli değil);
// iç içe yollar testler arasında kalmasın diye tüm ağaç dolaşılır.
async function clearAllStorage() {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const clearFolder = async (folder) => {
      const { items, prefixes } = await listAll(folder);
      await Promise.all([
        ...items.map((item) => deleteObject(item)),
        ...prefixes.map((prefix) => clearFolder(prefix)),
      ]);
    };
    await clearFolder(ref(ctx.storage()));
  });
}

async function seedFile(path, contentType = 'image/jpeg') {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await upload(ctx.storage(), path, { contentType });
  });
}

before(async () => {
  setLogLevel('error');
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync('firestore.rules', 'utf8'),
    },
    storage: {
      rules: readFileSync('storage.rules', 'utf8'),
    },
  });
});

beforeEach(async () => {
  await clearAllStorage();
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `admins/${ADMIN_UID}`), { createdAt: FIXED_TIME });
  });
});

after(async () => {
  await testEnv.cleanup();
});

// ── 1. Okuma: tekil dosya herkese, listeleme kapalı ─────────────────────

describe('Okuma', () => {
  for (const root of ROOTS) {
    it(`misafir ${root} altındaki dosyayı okuyabilir (getBytes, getMetadata)`, async () => {
      const path = `${root}/${VALID_NAME}`;
      await seedFile(path);
      const storage = guestStorage();
      await assertSucceeds(getBytes(ref(storage, path)));
      await assertSucceeds(getMetadata(ref(storage, path)));
    });
  }

  it('klasör listeleme misafir ve yönetici için reddedilir', async () => {
    await seedFile(`members/m1/${VALID_NAME}`);
    await assertFails(listAll(ref(guestStorage(), 'members/m1')));
    await assertFails(listAll(ref(adminStorage(), 'members/m1')));
  });

  it('tanımsız yoldaki dosya okunamaz', async () => {
    const path = `users/u1/${VALID_NAME}`;
    await seedFile(path);
    await assertFails(getBytes(ref(guestStorage(), path)));
    await assertFails(getMetadata(ref(adminStorage(), path)));
  });
});

// ── 2. Oluşturma: yalnız yönetici, geçerli ad / tür / boyut ─────────────

describe('Oluşturma, yönetici', () => {
  for (const root of ROOTS) {
    for (const { ext, contentType } of TYPES) {
      it(`${root} altına ${ext} (${contentType}) yüklenebilir`, async () => {
        await assertSucceeds(
          upload(adminStorage(), `${root}/${NAME_STEM}.${ext}`, { contentType }),
        );
      });
    }
  }

  it('boyut sınırın bir altında kabul, sınırda reddedilir', async () => {
    await assertSucceeds(
      upload(adminStorage(), `projects/p1/${NAME_STEM}.jpg`, { size: IMAGE_MAX_BYTES - 1 }),
    );
    await assertFails(
      upload(adminStorage(), `projects/p2/${NAME_STEM}.jpg`, { size: IMAGE_MAX_BYTES }),
    );
  });
});

describe('Oluşturma, red', () => {
  it('oturum açmış ama yönetici olmayan kullanıcı yükleyemez', async () => {
    await assertFails(upload(userStorage(), `projects/p1/${VALID_NAME}`));
  });

  it('misafir yükleyemez', async () => {
    await assertFails(upload(guestStorage(), `projects/p1/${VALID_NAME}`));
  });

  for (const contentType of ['image/gif', 'text/plain']) {
    it(`izinsiz içerik türü reddedilir: ${contentType}`, async () => {
      await assertFails(upload(adminStorage(), `projects/p1/${VALID_NAME}`, { contentType }));
    });
  }

  it('uzantısı içerik türüyle uyuşmayan dosya reddedilir (.png + image/jpeg)', async () => {
    await assertFails(
      upload(adminStorage(), `projects/p1/${NAME_STEM}.png`, { contentType: 'image/jpeg' }),
    );
  });

  for (const [label, path] of [
    ['sabit ad (logo.jpg)', 'club/main/logo.jpg'],
    ['büyük harfli hex', 'projects/p1/20261201T120000Z_0123456789ABCDEF.jpg'],
    ['yanlış uzantı (.jpeg)', `projects/p1/${NAME_STEM}.jpeg`],
    ['club altında main dışı kimlik', `club/other/${VALID_NAME}`],
    ['daha derin yol', `projects/p1/a/${VALID_NAME}`],
    ['kök düzeyi dosya', VALID_NAME],
  ]) {
    it(`geçersiz yol ya da ad reddedilir: ${label}`, async () => {
      await assertFails(upload(adminStorage(), path));
    });
  }
});

// ── 3. Değiştirme: güncelleme ve silme yok (D-10) ───────────────────────

describe('Değiştirme', () => {
  const path = `events/e1/${VALID_NAME}`;

  beforeEach(async () => {
    await seedFile(path);
  });

  it('aynı yola yeniden yükleme (yönetici) reddedilir', async () => {
    await assertFails(upload(adminStorage(), path));
  });

  it('üst veri güncellemesi (yönetici) reddedilir', async () => {
    await assertFails(
      updateMetadata(ref(adminStorage(), path), { customMetadata: { k: 'v' } }),
    );
  });

  it('silme (yönetici) reddedilir', async () => {
    await assertFails(deleteObject(ref(adminStorage(), path)));
  });
});
