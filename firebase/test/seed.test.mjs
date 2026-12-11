import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { after, beforeEach, describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';

import {
  ACCOUNTS_FILE,
  ADMINS_COLLECTION,
  CLUB_INFO_DOC_ID,
  IMAGE_CONTENT_TYPES,
  SEED_FILES,
  seed,
  storageBucketFor,
  TIMESTAMP_FIELDS,
  toFirestoreValue,
} from '../seed/seed.mjs';

const THIS_DIR = path.dirname(fileURLToPath(import.meta.url));
const FIREBASE_DIR = path.resolve(THIS_DIR, '..');
const REPO_ROOT = path.resolve(FIREBASE_DIR, '..');
const MOCK_DIR = path.join(REPO_ROOT, 'assets', 'mock');

const FIREBASERC = JSON.parse(
  readFileSync(path.join(FIREBASE_DIR, '.firebaserc'), 'utf8'),
);
const FIREBASE_JSON = JSON.parse(
  readFileSync(path.join(FIREBASE_DIR, 'firebase.json'), 'utf8'),
);

const PROJECT_ID = FIREBASERC.projects.default;
const HOST = FIREBASE_JSON.emulators.firestore?.host ?? '127.0.0.1';
const FIRESTORE_PORT = FIREBASE_JSON.emulators.firestore.port;
const AUTH_PORT = FIREBASE_JSON.emulators.auth.port;
const STORAGE_PORT = FIREBASE_JSON.emulators.storage.port;
const STORAGE_BUCKET = storageBucketFor(PROJECT_ID);

/** Geçici bir görsel klasörü kurar: iki görsel ve atlanması gereken bir nokta dosyası. */
function makeImagesDir() {
  const dir = mkdtempSync(path.join(tmpdir(), 'tf-seed-images-'));
  mkdirSync(path.join(dir, 'projects', 'p01'), { recursive: true });
  mkdirSync(path.join(dir, 'gallery', 'g01'), { recursive: true });
  writeFileSync(
    path.join(dir, 'projects', 'p01', '20261001T090001Z_00000000000000b1.jpg'),
    Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]),
  );
  writeFileSync(
    path.join(dir, 'gallery', 'g01', '20261001T100001Z_0000000000000001.png'),
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 1, 2, 3]),
  );
  writeFileSync(path.join(dir, '.DS_Store'), 'x');
  return dir;
}

const OWNER_HEADERS = { Authorization: 'Bearer owner' };

async function clearEmulators() {
  const fsRes = await fetch(
    `http://${HOST}:${FIRESTORE_PORT}/emulator/v1/projects/${PROJECT_ID}/databases/(default)/documents`,
    { method: 'DELETE', headers: OWNER_HEADERS },
  );
  assert.equal(fsRes.ok, true, `Firestore temizlenemedi: HTTP ${fsRes.status}`);

  const authRes = await fetch(
    `http://${HOST}:${AUTH_PORT}/emulator/v1/projects/${PROJECT_ID}/accounts`,
    { method: 'DELETE', headers: OWNER_HEADERS },
  );
  assert.equal(authRes.ok, true, `Auth temizlenemedi: HTTP ${authRes.status}`);
}

async function listCollectionDocs(collectionName) {
  const res = await fetch(
    `http://${HOST}:${FIRESTORE_PORT}/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionName}?pageSize=100`,
    { headers: OWNER_HEADERS },
  );
  assert.equal(res.ok, true, `${collectionName} listelenemedi: HTTP ${res.status}`);
  const body = await res.json();
  return body.documents ?? [];
}

async function getDocRaw(collectionName, docId, headers = OWNER_HEADERS) {
  return fetch(
    `http://${HOST}:${FIRESTORE_PORT}/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collectionName}/${docId}`,
    { headers },
  );
}

async function listAuthAccounts() {
  const res = await fetch(
    `http://${HOST}:${AUTH_PORT}/identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:query`,
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...OWNER_HEADERS },
      body: JSON.stringify({}),
    },
  );
  assert.equal(res.ok, true, `Auth hesapları sorgulanamadı: HTTP ${res.status}`);
  const body = await res.json();
  return body.userInfo ?? [];
}

// ── 1. Birim testleri: toFirestoreValue ────────────────────────────────

describe('toFirestoreValue', () => {
  it('ISO metnini (Z, ofset ve milisaniyeli) zaman alanlarında timestampValue, diğer alanlarda stringValue yapar', () => {
    const iso = '2026-10-22T11:00:00Z';
    for (const field of TIMESTAMP_FIELDS) {
      assert.deepEqual(toFirestoreValue(iso, field), {
        timestampValue: '2026-10-22T11:00:00.000Z',
      });
    }
    assert.deepEqual(toFirestoreValue('2026-10-22T14:00:00+03:00', 'eventTime'), {
      timestampValue: '2026-10-22T11:00:00.000Z',
    });
    assert.deepEqual(toFirestoreValue('2026-10-22T11:00:00.123Z', 'createdAt'), {
      timestampValue: '2026-10-22T11:00:00.123Z',
    });
    assert.deepEqual(toFirestoreValue(iso, 'description'), {
      stringValue: iso,
    });
    assert.deepEqual(toFirestoreValue('merhaba', 'name'), {
      stringValue: 'merhaba',
    });
  });

  it('null, tamsayı, ondalık, bool, dizi ve iç içe nesneyi (iç zaman alanıyla) doğru çevirir', () => {
    assert.deepEqual(toFirestoreValue(null, 'deletedAt'), { nullValue: null });
    assert.deepEqual(toFirestoreValue(42, 'memberCount'), {
      integerValue: '42',
    });
    assert.deepEqual(toFirestoreValue(0, 'displayOrder'), {
      integerValue: '0',
    });
    assert.deepEqual(toFirestoreValue(3.5, 'ratio'), { doubleValue: 3.5 });
    assert.deepEqual(toFirestoreValue(true, 'isActive'), {
      booleanValue: true,
    });
    assert.deepEqual(toFirestoreValue(false, 'isDeleted'), {
      booleanValue: false,
    });
    assert.deepEqual(toFirestoreValue([], 'images'), {
      arrayValue: { values: [] },
    });
    assert.deepEqual(
      toFirestoreValue(
        [
          {
            path: 'events/e02/a.jpg',
            title: 'Örnek',
            createdAt: '2026-10-22T11:00:00Z',
          },
        ],
        'images',
      ),
      {
        arrayValue: {
          values: [
            {
              mapValue: {
                fields: {
                  path: { stringValue: 'events/e02/a.jpg' },
                  title: { stringValue: 'Örnek' },
                  createdAt: { timestampValue: '2026-10-22T11:00:00.000Z' },
                },
              },
            },
          ],
        },
      },
    );
  });

  it('geçersiz/saat-dilimsiz zaman metni, sonlu olmayan sayı ve bilinmeyen tiplerde dosya/alan adıyla hata fırlatır', () => {
    assert.throws(
      () => toFirestoreValue('zaman-degil', 'eventTime', 'events.json'),
      (err) =>
        err instanceof TypeError &&
        err.message.includes('events.json') &&
        err.message.includes('eventTime'),
    );
    assert.throws(
      () => toFirestoreValue('2026-10-22T11:00:00', 'eventTime', 'events.json'),
      TypeError,
    );
    assert.throws(
      () => toFirestoreValue(Number.NaN, 'memberCount', 'club_info.json'),
      (err) =>
        err instanceof TypeError &&
        err.message.includes('club_info.json') &&
        err.message.includes('memberCount'),
    );
    assert.throws(() => toFirestoreValue(Number.POSITIVE_INFINITY, 'count'), TypeError);
    assert.throws(
      () => toFirestoreValue(undefined, 'badField', 'projects.json'),
      (err) =>
        err instanceof TypeError &&
        err.message.includes('projects.json') &&
        err.message.includes('badField'),
    );
    assert.throws(() => toFirestoreValue(Symbol('x'), 'sym'), TypeError);
    assert.throws(() => toFirestoreValue(() => {}, 'fn'), TypeError);
    assert.throws(() => toFirestoreValue(new Date(), 'createdAt'), TypeError);
  });
});

// ── 2. Güvenlik kilidi ve HTTP hata yolları ────────────────────────────

describe('seed() güvenlik kilidi ve hata yolları', () => {
  it('demo- dışı projectId, yerel dışı host, geçersiz port ya da boş mockDir ile tek istek atmadan exitCode=2 fırlatır', async () => {
    let fetchCalls = 0;
    const forbiddenFetch = async () => {
      fetchCalls += 1;
      throw new Error('fetch çağrılmamalıydı');
    };

    const invalidConfigs = [
      { projectId: 'gu-teknofest-gercek', host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: 'demo-', host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: 'demo-   ', host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: PROJECT_ID, host: '10.0.0.5', firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: PROJECT_ID, host: HOST, firestorePort: 0, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: PROJECT_ID, host: HOST, firestorePort: 70000, authPort: AUTH_PORT, mockDir: MOCK_DIR },
      { projectId: PROJECT_ID, host: HOST, firestorePort: FIRESTORE_PORT, authPort: undefined, mockDir: MOCK_DIR },
      { projectId: PROJECT_ID, host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: '' },
      { projectId: PROJECT_ID, host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR, imagesDir: '/tmp', storagePort: undefined, storageBucket: STORAGE_BUCKET },
      { projectId: PROJECT_ID, host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR, imagesDir: '/tmp', storagePort: STORAGE_PORT, storageBucket: 'gu-teknofest.appspot.com' },
      { projectId: PROJECT_ID, host: HOST, firestorePort: FIRESTORE_PORT, authPort: AUTH_PORT, mockDir: MOCK_DIR, imagesDir: '', storagePort: STORAGE_PORT, storageBucket: STORAGE_BUCKET },
    ];

    for (const cfg of invalidConfigs) {
      await assert.rejects(
        () => seed({ ...cfg, fetchImpl: forbiddenFetch, log: () => {} }),
        (err) => err.exitCode === 2,
      );
    }

    assert.equal(fetchCalls, 0);
  });

  it('localhost adresi kabul edilir; Firestore/Auth HTTP 500 hatalarında durur ve hata mesajına şifre sızdırmaz', async () => {
    const accounts = JSON.parse(
      readFileSync(path.join(MOCK_DIR, ACCOUNTS_FILE), 'utf8'),
    );

    // Firestore 500 hatası
    await assert.rejects(
      () =>
        seed({
          projectId: PROJECT_ID,
          host: 'localhost',
          firestorePort: FIRESTORE_PORT,
          authPort: AUTH_PORT,
          mockDir: MOCK_DIR,
          fetchImpl: async () => new Response('internal error', { status: 500 }),
          log: () => {},
        }),
      (err) =>
        err instanceof Error &&
        err.message.includes('clubInfo/main') &&
        err.message.includes('HTTP 500'),
    );

    // Auth 500 hatası (duplicate dışı): hata mesajında şifre geçmemeli
    await assert.rejects(
      () =>
        seed({
          projectId: PROJECT_ID,
          host: 'localhost',
          firestorePort: FIRESTORE_PORT,
          authPort: AUTH_PORT,
          mockDir: MOCK_DIR,
          fetchImpl: async (url) => {
            if (String(url).includes('/identitytoolkit.googleapis.com/')) {
              return new Response('INTERNAL_ERROR', { status: 500 });
            }
            return new Response('{}', { status: 200 });
          },
          log: () => {},
        }),
      (err) => {
        if (!(err instanceof Error)) return false;
        for (const account of accounts) {
          if (err.message.includes(account.password)) return false;
        }
        return err.message.includes('HTTP 500');
      },
    );
  });

  it('görselleri yerel Storage adresine multipart ve doğru içerik türüyle yükler; klasör yoksa notla geçer', async () => {
    const imagesDir = makeImagesDir();
    try {
      const uploads = [];
      const logs = [];
      const fakeFetch = async (url, init) => {
        if (String(url).includes(`:${STORAGE_PORT}/`)) {
          uploads.push({ url: String(url), init });
        }
        return new Response('{}', { status: 200 });
      };
      const config = {
        projectId: PROJECT_ID,
        host: HOST,
        firestorePort: FIRESTORE_PORT,
        authPort: AUTH_PORT,
        mockDir: MOCK_DIR,
        storagePort: STORAGE_PORT,
        storageBucket: STORAGE_BUCKET,
        fetchImpl: fakeFetch,
      };

      const result = await seed({ ...config, imagesDir, log: (line) => logs.push(line) });

      assert.equal(result.images, 2);
      assert.equal(logs.includes('  görseller: 2 dosya'), true, logs.join('\n'));
      const names = uploads.map(({ url }) => new URL(url).searchParams.get('name'));
      assert.deepEqual(names, [
        'gallery/g01/20261001T100001Z_0000000000000001.png',
        'projects/p01/20261001T090001Z_00000000000000b1.jpg',
      ]);
      for (const { url, init } of uploads) {
        assert.equal(
          url.startsWith(`http://${HOST}:${STORAGE_PORT}/v0/b/${STORAGE_BUCKET}/o?`),
          true,
          url,
        );
        assert.equal(init.method, 'POST');
        assert.equal(init.headers.Authorization, 'Bearer owner');
        assert.match(init.headers['Content-Type'], /^multipart\/related; boundary=/);
        const name = new URL(url).searchParams.get('name');
        const contentType = IMAGE_CONTENT_TYPES[path.extname(name)];
        assert.equal(
          init.body.toString('latin1').includes(`"contentType":"${contentType}"`),
          true,
        );
      }

      const missingLogs = [];
      const missing = await seed({
        ...config,
        imagesDir: path.join(imagesDir, 'yok'),
        log: (line) => missingLogs.push(line),
      });
      assert.equal(missing.images, 0);
      assert.equal(
        missingLogs.some((line) => line.startsWith('  görseller: klasör yok')),
        true,
      );

      writeFileSync(path.join(imagesDir, 'projects', 'p01', 'not.gif'), 'x');
      await assert.rejects(
        () => seed({ ...config, imagesDir, log: () => {} }),
        (err) => err instanceof TypeError && err.message.includes('not.gif'),
      );
    } finally {
      rmSync(imagesDir, { recursive: true, force: true });
    }
  });
});

// ── 3. Emülatöre yazım, hesaplar, idempotency ve çıktı güvenliği ───────

describe('seed() emülatör bütünleşme testleri', () => {
  beforeEach(async () => {
    await clearEmulators();
  });

  after(async () => {
    await clearEmulators();
  });

  it('beş koleksiyonu, zaman tiplerini, silinmiş kayıtları ve kimliksiz gövdeleri doğru yazar', async () => {
    await seed({
      projectId: PROJECT_ID,
      host: HOST,
      firestorePort: FIRESTORE_PORT,
      authPort: AUTH_PORT,
      mockDir: MOCK_DIR,
      log: () => {},
    });

    // clubInfo/main alanları ve zaman tipi
    const expectedClub = JSON.parse(
      readFileSync(path.join(MOCK_DIR, 'club_info.json'), 'utf8'),
    );
    const clubRes = await getDocRaw('clubInfo', CLUB_INFO_DOC_ID);
    assert.equal(clubRes.status, 200);
    const clubDoc = await clubRes.json();
    assert.equal(
      Number(clubDoc.fields.memberCount?.integerValue),
      expectedClub.memberCount,
    );
    assert.equal(
      clubDoc.fields.isApplicationOpen?.booleanValue,
      expectedClub.isApplicationOpen,
    );
    assert.equal(typeof clubDoc.fields.updatedAt?.timestampValue, 'string');
    assert.equal('id' in clubDoc.fields, false);

    // projects, events, members, gallery sayıları, kimlik eşleşmesi ve id alanı yokluğu
    for (const [baseName, colName] of Object.entries(SEED_FILES)) {
      if (baseName === 'club_info') continue;
      const expected = JSON.parse(
        readFileSync(path.join(MOCK_DIR, `${baseName}.json`), 'utf8'),
      );
      const docs = await listCollectionDocs(colName);
      assert.equal(
        docs.length,
        expected.length,
        `${colName} belge sayısı JSON ile eşit olmalı`,
      );
      const actualIds = new Set(docs.map((d) => d.name.split('/').at(-1)));
      const expectedIds = new Set(expected.map((item) => item.id));
      assert.deepEqual(actualIds, expectedIds);
      for (const d of docs) {
        assert.equal(
          'id' in (d.fields ?? {}),
          false,
          `${colName} belgesinde id alanı gövdeye yazılmamalı`,
        );
      }
    }

    // Silinmiş proje kaydı korunuyor (p04)
    const deletedProjectRes = await getDocRaw('projects', 'p04');
    assert.equal(deletedProjectRes.status, 200);
    const deletedProject = await deletedProjectRes.json();
    assert.equal(deletedProject.fields.isDeleted?.booleanValue, true);
    assert.equal(
      typeof deletedProject.fields.deletedAt?.timestampValue,
      'string',
    );

    // Etkinlik eventTime timestamp tipinde ve iç içe images korunuyor
    const eventRes = await getDocRaw('events', 'e02');
    assert.equal(eventRes.status, 200);
    const eventDoc = await eventRes.json();
    assert.equal(typeof eventDoc.fields.eventTime?.timestampValue, 'string');
    const expectedEvents = JSON.parse(
      readFileSync(path.join(MOCK_DIR, 'events.json'), 'utf8'),
    );
    assert.equal(
      eventDoc.fields.images?.arrayValue?.values?.length,
      expectedEvents.find((event) => event.id === 'e02').images.length,
    );

    // Başvuru tohumlanmaz
    const applications = await listCollectionDocs('applications');
    assert.equal(applications.length, 0);
  });

  it('admin_accounts.json hesaplarını aynı uid ile açar, yalnız isAdmin için admins/{uid} yazar ve kurallarla uyumludur', async () => {
    const accounts = JSON.parse(
      readFileSync(path.join(MOCK_DIR, ACCOUNTS_FILE), 'utf8'),
    );
    assert.equal(accounts.some((a) => a.isAdmin === true), true);
    assert.equal(accounts.some((a) => a.isAdmin === false), true);

    await seed({
      projectId: PROJECT_ID,
      host: HOST,
      firestorePort: FIRESTORE_PORT,
      authPort: AUTH_PORT,
      mockDir: MOCK_DIR,
      log: () => {},
    });

    for (const account of accounts) {
      const signInRes = await fetch(
        `http://${HOST}:${AUTH_PORT}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo-api-key`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            email: account.email,
            password: account.password,
            returnSecureToken: true,
          }),
        },
      );
      assert.equal(
        signInRes.ok,
        true,
        `${account.email} ile giriş başarısız: HTTP ${signInRes.status}`,
      );
      const signInBody = await signInRes.json();
      assert.equal(signInBody.localId, account.uid);

      const userHeaders = { Authorization: `Bearer ${signInBody.idToken}` };
      const adminDocRes = await getDocRaw('admins', account.uid, userHeaders);
      const deletedProjectRes = await getDocRaw('projects', 'p04', userHeaders);

      if (account.isAdmin) {
        assert.equal(adminDocRes.status, 200);
        const adminDoc = await adminDocRes.json();
        assert.equal(adminDoc.fields.email?.stringValue, account.email);
        assert.equal(
          typeof adminDoc.fields.createdAt?.timestampValue,
          'string',
        );
        // Yönetici gerçek kurallar üzerinden silinmiş projeyi okuyabilir
        assert.equal(deletedProjectRes.status, 200);
      } else {
        assert.equal(adminDocRes.status, 404);
        // Yönetici olmayan üye gerçek kurallar üzerinden silinmiş projeyi okuyamaz
        assert.equal(deletedProjectRes.status, 403);
      }
    }
  });

  it('ikinci seed() çağrısı idempotenttir ve çıktıda hiçbir şifre geçmez', async () => {
    const accounts = JSON.parse(
      readFileSync(path.join(MOCK_DIR, ACCOUNTS_FILE), 'utf8'),
    );
    const expectedAdminCount = accounts.filter((a) => a.isAdmin).length;
    const logs = [];
    const runSeed = () =>
      seed({
        projectId: PROJECT_ID,
        host: HOST,
        firestorePort: FIRESTORE_PORT,
        authPort: AUTH_PORT,
        mockDir: MOCK_DIR,
        log: (line) => logs.push(line),
      });

    const first = await runSeed();
    assert.equal(
      first.accounts.every((a) => a.status === 'created'),
      true,
      'İlk koşumda tüm hesaplar yeni açılmalı',
    );

    const second = await runSeed();
    assert.deepEqual(second.counts, first.counts);
    assert.equal(
      second.accounts.every((a) => a.status === 'skipped'),
      true,
      'İkinci koşumda tüm hesaplar atlanmalı',
    );

    // Gerçek Firestore belge sayıları (clubInfo ve admins dahil)
    assert.equal((await listCollectionDocs('clubInfo')).length, 1);
    assert.equal((await listCollectionDocs('admins')).length, expectedAdminCount);
    for (const [baseName, colName] of Object.entries(SEED_FILES)) {
      if (baseName === 'club_info') continue;
      const expected = JSON.parse(
        readFileSync(path.join(MOCK_DIR, `${baseName}.json`), 'utf8'),
      );
      const docs = await listCollectionDocs(colName);
      assert.equal(docs.length, expected.length);
    }

    const authAccounts = await listAuthAccounts();
    assert.equal(authAccounts.length, accounts.length);

    const joinedOutput = logs.join('\n');
    for (const account of accounts) {
      assert.equal(
        joinedOutput.includes(account.password),
        false,
        'Çıktıda şifre geçmemeli',
      );
      assert.equal(
        joinedOutput.includes(account.email),
        true,
        'Çıktıda hesap e-postası yer almalı',
      );
    }
  });
});

// ── 4. Storage emülatörüne görsel yükleme ──────────────────────────────

describe('seed() Storage emülatörü', () => {
  it('görselleri yollarıyla ve içerik türüyle yazar; ikinci çağrı üzerine yazar', async () => {
    const imagesDir = makeImagesDir();
    try {
      const runSeed = () =>
        seed({
          projectId: PROJECT_ID,
          host: HOST,
          firestorePort: FIRESTORE_PORT,
          authPort: AUTH_PORT,
          mockDir: MOCK_DIR,
          imagesDir,
          storagePort: STORAGE_PORT,
          storageBucket: STORAGE_BUCKET,
          log: () => {},
        });
      assert.equal((await runSeed()).images, 2);
      assert.equal((await runSeed()).images, 2);

      for (const [name, contentType] of [
        ['projects/p01/20261001T090001Z_00000000000000b1.jpg', 'image/jpeg'],
        ['gallery/g01/20261001T100001Z_0000000000000001.png', 'image/png'],
      ]) {
        const res = await fetch(
          `http://${HOST}:${STORAGE_PORT}/v0/b/${STORAGE_BUCKET}/o/${encodeURIComponent(name)}`,
          { headers: OWNER_HEADERS },
        );
        assert.equal(res.status, 200, name);
        const meta = await res.json();
        assert.equal(meta.contentType, contentType, name);
        assert.equal(Number(meta.size), 7, name);
      }
    } finally {
      rmSync(imagesDir, { recursive: true, force: true });
      await clearEmulators();
    }
  });
});

// ── 5. Dart FirestoreCollections iki yönlü parite ──────────────────────

describe('SEED_FILES ↔ FirestoreCollections paritesi', () => {
  it('SEED_FILES ve CLUB_INFO_DOC_ID, firestore_collections.dart sabitleriyle iki yönlü aynıdır', () => {
    const dartSource = readFileSync(
      path.join(
        REPO_ROOT,
        'packages',
        'tf_data',
        'lib',
        'src',
        'constants',
        'firestore_collections.dart',
      ),
      'utf8',
    );
    const constants = {};
    const re = /static const String\s+([A-Za-z0-9_]+)\s*=\s*'([^']+)'\s*;/g;
    for (const match of dartSource.matchAll(re)) {
      constants[match[1]] = match[2];
    }

    assert.equal(CLUB_INFO_DOC_ID, constants.clubInfoDoc);
    assert.equal(ADMINS_COLLECTION, constants.admins);

    // `clubInfoDoc` belge kimliğidir; `applications` bilinçli olarak tohumlanmaz
    // (#74); `admins` ayrı olarak `ACCOUNTS_FILE` üzerinden tohumlanır (#73, #74).
    const nonSeededKeys = new Set(['clubInfoDoc', 'applications', 'admins']);
    const dartCollections = new Set(
      Object.entries(constants)
        .filter(([key]) => !nonSeededKeys.has(key))
        .map(([, value]) => value),
    );
    const seedCollections = new Set(Object.values(SEED_FILES));

    assert.deepEqual(seedCollections, dartCollections);
    assert.equal(SEED_FILES.club_info, constants.clubInfo);
    assert.equal(SEED_FILES.projects, constants.projects);
    assert.equal(SEED_FILES.events, constants.events);
    assert.equal(SEED_FILES.members, constants.members);
    assert.equal(SEED_FILES.gallery, constants.gallery);
  });

  it('storageBucketFor(), FirebaseConstants.emulatorStorageBucket ile aynıdır', () => {
    const dartSource = readFileSync(
      path.join(REPO_ROOT, 'lib', 'core', 'constants', 'firebase_constants.dart'),
      'utf8',
    );
    const match = dartSource.match(
      /static const String\s+emulatorStorageBucket\s*=\s*'([^']+)'\s*;/,
    );
    assert.notEqual(match, null);
    assert.equal(STORAGE_BUCKET, match[1]);
  });
});
