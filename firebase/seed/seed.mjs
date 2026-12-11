import { randomUUID } from 'node:crypto';
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

/**
 * `assets/mock/<ad>.json` dosya adları → Firestore koleksiyon adları.
 * Değerler `packages/tf_data/lib/src/constants/firestore_collections.dart`
 * sabitleriyle testle eşitlenir (`firebase/test/seed.test.mjs`).
 */
export const SEED_FILES = Object.freeze({
  club_info: 'clubInfo',
  projects: 'projects',
  events: 'events',
  members: 'members',
  gallery: 'gallery',
});

/** ISO-8601 metinleri Firestore `timestampValue` tipine çevrilen alan adları. */
export const TIMESTAMP_FIELDS = Object.freeze([
  'createdAt',
  'updatedAt',
  'deletedAt',
  'eventTime',
]);

/** Test hesaplarının tek kaynağı (`assets/mock/` altında, #58). */
export const ACCOUNTS_FILE = 'admin_accounts.json';

/** `clubInfo` tek belge kimliği (`FirestoreCollections.clubInfoDoc`). */
export const CLUB_INFO_DOC_ID = 'main';
/** Yönetici izin listesi koleksiyonu (`FirestoreCollections.admins`). */
export const ADMINS_COLLECTION = 'admins';

/**
 * Demo görsellerinin uzantı → içerik türü eşlemesi
 * (`StoragePaths.extensionByContentType` ile aynı türler).
 */
export const IMAGE_CONTENT_TYPES = Object.freeze({
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.png': 'image/png',
  '.webp': 'image/webp',
});

/**
 * Emülatörün varsayılan Storage kovası
 * (`FirebaseConstants.emulatorStorageBucket` ile testle eşitlenir).
 */
export function storageBucketFor(projectId) {
  return `${projectId}.appspot.com`;
}
const ALLOWED_HOSTS = new Set(['127.0.0.1', 'localhost']);
const ISO_TIMESTAMP_RE =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})$/;

function createGuardError(message) {
  const error = new Error(message);
  error.exitCode = 2;
  return error;
}

function assertEmulatorTarget({
  projectId,
  host,
  firestorePort,
  authPort,
  imagesDir,
  storagePort,
  storageBucket,
}) {
  if (
    typeof projectId !== 'string' ||
    projectId.trim() !== projectId ||
    !projectId.startsWith('demo-') ||
    projectId.length <= 'demo-'.length
  ) {
    throw createGuardError(
      `Güvenlik kilidi: proje kimliği "demo-" öneki taşımalı (verilen: ${JSON.stringify(projectId)}). Gerçek projeye yazım yasaktır.`,
    );
  }
  if (typeof host !== 'string' || !ALLOWED_HOSTS.has(host)) {
    throw createGuardError(
      `Güvenlik kilidi: yalnızca yerel emülatör adresine (127.0.0.1 / localhost) yazılabilir (verilen: ${JSON.stringify(host)}).`,
    );
  }
  const ports = [
    ['firestorePort', firestorePort],
    ['authPort', authPort],
  ];
  if (imagesDir !== undefined) {
    if (typeof imagesDir !== 'string' || imagesDir.length === 0) {
      throw createGuardError('imagesDir dizin yolu boş olamaz.');
    }
    if (
      typeof storageBucket !== 'string' ||
      !storageBucket.startsWith('demo-') ||
      storageBucket.length <= 'demo-'.length
    ) {
      throw createGuardError(
        `Güvenlik kilidi: Storage kovası "demo-" öneki taşımalı (verilen: ${JSON.stringify(storageBucket)}). Gerçek projeye yazım yasaktır.`,
      );
    }
    ports.push(['storagePort', storagePort]);
  }
  for (const [label, port] of ports) {
    if (!Number.isInteger(port) || port < 1 || port > 65535) {
      throw createGuardError(
        `Geçersiz ${label}: ${JSON.stringify(port)} (1-65535 arası tamsayı olmalı).`,
      );
    }
  }
}

function isPlainObject(value) {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    return false;
  }
  const proto = Object.getPrototypeOf(value);
  return proto === Object.prototype || proto === null;
}

function fieldLabel(key, fileName) {
  if (fileName && key) return `${fileName} (${key})`;
  if (fileName) return fileName;
  if (key) return `alan "${key}"`;
  return 'değer';
}

/**
 * Bir JSON değerini Firestore REST API v1 değer nesnesine çevirir.
 *
 * [key] `TIMESTAMP_FIELDS` içindeyse geçerli ISO-8601 metni `timestampValue`
 * olur; bilinmeyen tiplerde dosya/alan adını içeren hata fırlatır.
 */
export function toFirestoreValue(value, key, fileName = '') {
  if (value === null) {
    return { nullValue: null };
  }
  if (typeof value === 'boolean') {
    return { booleanValue: value };
  }
  if (typeof value === 'number') {
    if (!Number.isFinite(value)) {
      throw new TypeError(
        `Desteklenmeyen sayısal değer (${String(value)}): ${fieldLabel(key, fileName)}`,
      );
    }
    return Number.isInteger(value)
      ? { integerValue: String(value) }
      : { doubleValue: value };
  }
  if (typeof value === 'string') {
    if (key !== undefined && TIMESTAMP_FIELDS.includes(key)) {
      if (!ISO_TIMESTAMP_RE.test(value) || Number.isNaN(Date.parse(value))) {
        throw new TypeError(
          `Geçersiz ISO-8601 zaman metni (${JSON.stringify(value)}): ${fieldLabel(key, fileName)}`,
        );
      }
      return { timestampValue: new Date(value).toISOString() };
    }
    return { stringValue: value };
  }
  if (Array.isArray(value)) {
    return {
      arrayValue: {
        values: value.map((item) => toFirestoreValue(item, undefined, fileName)),
      },
    };
  }
  if (isPlainObject(value)) {
    const fields = {};
    for (const [childKey, childValue] of Object.entries(value)) {
      fields[childKey] = toFirestoreValue(childValue, childKey, fileName);
    }
    return { mapValue: { fields } };
  }
  throw new TypeError(
    `Desteklenmeyen tip (${typeof value}): ${fieldLabel(key, fileName)}`,
  );
}

function toFirestoreFields(record, fileName) {
  const fields = {};
  for (const [key, value] of Object.entries(record)) {
    fields[key] = toFirestoreValue(value, key, fileName);
  }
  return fields;
}

function readJson(filePath) {
  return JSON.parse(readFileSync(filePath, 'utf8'));
}

async function patchFirestoreDoc({
  fetchImpl,
  host,
  firestorePort,
  projectId,
  collectionName,
  docId,
  fields,
}) {
  const url =
    `http://${host}:${firestorePort}/v1/projects/` +
    `${encodeURIComponent(projectId)}/databases/(default)/documents/` +
    `${encodeURIComponent(collectionName)}/${encodeURIComponent(docId)}`;
  const response = await fetchImpl(url, {
    method: 'PATCH',
    headers: {
      'Content-Type': 'application/json',
      Authorization: 'Bearer owner',
    },
    body: JSON.stringify({ fields }),
  });
  if (!response.ok) {
    const detail = await response.text();
    throw new Error(
      `Firestore yazım hatası (${collectionName}/${docId}, HTTP ${response.status}): ${detail}`,
    );
  }
}

async function createAuthAccount({
  fetchImpl,
  host,
  authPort,
  projectId,
  account,
}) {
  const url =
    `http://${host}:${authPort}/identitytoolkit.googleapis.com/v1/projects/` +
    `${encodeURIComponent(projectId)}/accounts`;
  const response = await fetchImpl(url, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: 'Bearer owner',
    },
    body: JSON.stringify({
      localId: account.uid,
      email: account.email,
      password: account.password,
    }),
  });
  if (response.ok) {
    return 'created';
  }
  const detail = await response.text();
  if (
    detail.includes('DUPLICATE_LOCAL_ID') ||
    detail.includes('EMAIL_EXISTS')
  ) {
    return 'skipped';
  }
  throw new Error(
    `Auth hesap oluşturma hatası (${account.email}, HTTP ${response.status}): ${detail}`,
  );
}

function listImageFiles(imagesDir) {
  return readdirSync(imagesDir, { recursive: true })
    .map((entry) => String(entry))
    .filter((relative) => {
      const segments = relative.split(path.sep);
      if (segments.some((segment) => segment.startsWith('.'))) return false;
      return statSync(path.join(imagesDir, relative)).isFile();
    })
    .map((relative) => relative.split(path.sep).join('/'))
    .sort();
}

/**
 * Bir dosyayı Storage emülatörüne `multipart` yüklemeyle yazar. Emülatör
 * `uploadType=media` isteğinde `Content-Type` başlığını yok sayıp nesneyi
 * `application/octet-stream` olarak kaydettiği için içerik türü meta veri
 * parçasında gönderilir. Aynı adla tekrar yükleme nesnenin üzerine yazar.
 */
async function uploadStorageObject({
  fetchImpl,
  host,
  storagePort,
  storageBucket,
  objectName,
  contentType,
  data,
}) {
  const boundary = `tf-seed-${randomUUID()}`;
  const metadata = JSON.stringify({ name: objectName, contentType });
  const body = Buffer.concat([
    Buffer.from(
      `--${boundary}\r\nContent-Type: application/json; charset=utf-8\r\n\r\n` +
        `${metadata}\r\n--${boundary}\r\nContent-Type: ${contentType}\r\n\r\n`,
    ),
    data,
    Buffer.from(`\r\n--${boundary}--`),
  ]);
  const url =
    `http://${host}:${storagePort}/v0/b/${encodeURIComponent(storageBucket)}` +
    `/o?name=${encodeURIComponent(objectName)}`;
  const response = await fetchImpl(url, {
    method: 'POST',
    headers: {
      'Content-Type': `multipart/related; boundary=${boundary}`,
      'X-Goog-Upload-Protocol': 'multipart',
      Authorization: 'Bearer owner',
    },
    body,
  });
  if (!response.ok) {
    const detail = await response.text();
    throw new Error(
      `Storage yükleme hatası (${objectName}, HTTP ${response.status}): ${detail}`,
    );
  }
}

/**
 * [imagesDir] altındaki her dosyayı (özyinelemeli, nokta ile başlayanlar
 * hariç) klasöre göre yolu nesne adı olacak biçimde yükler. Klasör yoksa ya da
 * boşsa `null` / `0` döner; desteklenmeyen uzantıda hata fırlatır.
 */
async function uploadDemoImages({
  fetchImpl,
  host,
  storagePort,
  storageBucket,
  imagesDir,
}) {
  if (!existsSync(imagesDir)) return null;
  const files = listImageFiles(imagesDir);
  for (const objectName of files) {
    const extension = path.extname(objectName).toLowerCase();
    const contentType = IMAGE_CONTENT_TYPES[extension];
    if (contentType === undefined) {
      throw new TypeError(
        `Desteklenmeyen görsel uzantısı (${objectName}); izinli: ${Object.keys(IMAGE_CONTENT_TYPES).join(', ')}`,
      );
    }
    await uploadStorageObject({
      fetchImpl,
      host,
      storagePort,
      storageBucket,
      objectName,
      contentType,
      data: readFileSync(path.join(imagesDir, objectName)),
    });
  }
  return files.length;
}

/**
 * Yerel Firestore ve Auth emülatörlerine `assets/mock/*.json` örnek verilerini
 * ve test hesaplarını (`admin_accounts.json`) idempotent olarak yükler.
 * [imagesDir] verilirse oradaki demo görsellerini (`firebase/demo/images/`)
 * aynı yollarla Storage emülatörüne de yükler.
 *
 * Yalnızca `demo-` önekli proje kimliği ve Storage kovası ile
 * `127.0.0.1` / `localhost` adresiyle çalışır; şifreleri hiçbir çıktıya
 * yazmaz; hiçbir belgeyi silmez.
 */
export async function seed({
  projectId,
  host,
  firestorePort,
  authPort,
  mockDir,
  imagesDir,
  storagePort,
  storageBucket,
  fetchImpl = fetch,
  log = console.log,
} = {}) {
  assertEmulatorTarget({
    projectId,
    host,
    firestorePort,
    authPort,
    imagesDir,
    storagePort,
    storageBucket,
  });

  if (typeof mockDir !== 'string' || mockDir.length === 0) {
    throw createGuardError('mockDir dizin yolu verilmelidir.');
  }

  const counts = {};

  for (const [baseName, collectionName] of Object.entries(SEED_FILES)) {
    const fileName = `${baseName}.json`;
    const filePath = path.join(mockDir, fileName);
    const data = readJson(filePath);

    if (baseName === 'club_info') {
      if (!isPlainObject(data)) {
        throw new TypeError(`${fileName} bir JSON nesnesi olmalıdır.`);
      }
      const { id: _ignoredId, ...rest } = data;
      const fields = toFirestoreFields(rest, fileName);
      await patchFirestoreDoc({
        fetchImpl,
        host,
        firestorePort,
        projectId,
        collectionName,
        docId: CLUB_INFO_DOC_ID,
        fields,
      });
      counts[collectionName] = 1;
      continue;
    }

    if (!Array.isArray(data)) {
      throw new TypeError(`${fileName} bir JSON dizisi olmalıdır.`);
    }
    for (const record of data) {
      if (!isPlainObject(record)) {
        throw new TypeError(`${fileName} içindeki her kayıt nesne olmalıdır.`);
      }
      if (typeof record.id !== 'string' || record.id.length === 0) {
        throw new TypeError(
          `${fileName} içindeki kayıtta geçerli bir "id" alanı yok.`,
        );
      }
      const { id, ...rest } = record;
      const fields = toFirestoreFields(rest, fileName);
      await patchFirestoreDoc({
        fetchImpl,
        host,
        firestorePort,
        projectId,
        collectionName,
        docId: id,
        fields,
      });
    }
    counts[collectionName] = data.length;
  }

  const accountsPath = path.join(mockDir, ACCOUNTS_FILE);
  const accounts = readJson(accountsPath);
  if (!Array.isArray(accounts)) {
    throw new TypeError(`${ACCOUNTS_FILE} bir JSON dizisi olmalıdır.`);
  }

  const accountSummary = [];
  let adminCount = 0;

  for (const account of accounts) {
    if (
      !isPlainObject(account) ||
      typeof account.uid !== 'string' ||
      account.uid.length === 0 ||
      typeof account.email !== 'string' ||
      account.email.length === 0 ||
      typeof account.password !== 'string' ||
      account.password.length === 0 ||
      typeof account.isAdmin !== 'boolean'
    ) {
      throw new TypeError(
        `${ACCOUNTS_FILE} içinde geçersiz hesap kaydı (uid, email, password, isAdmin zorunlu).`,
      );
    }

    const status = await createAuthAccount({
      fetchImpl,
      host,
      authPort,
      projectId,
      account,
    });
    accountSummary.push({
      uid: account.uid,
      email: account.email,
      isAdmin: account.isAdmin,
      status,
    });

    if (account.isAdmin) {
      const adminFields = toFirestoreFields(
        {
          email: account.email,
          createdAt: new Date().toISOString(),
        },
        ACCOUNTS_FILE,
      );
      await patchFirestoreDoc({
        fetchImpl,
        host,
        firestorePort,
        projectId,
        collectionName: ADMINS_COLLECTION,
        docId: account.uid,
        fields: adminFields,
      });
      adminCount += 1;
    }
  }

  counts[ADMINS_COLLECTION] = adminCount;

  let images;
  if (imagesDir !== undefined) {
    images = await uploadDemoImages({
      fetchImpl,
      host,
      storagePort,
      storageBucket,
      imagesDir,
    });
  }

  const lines = [
    `Emülatör tohumlandı (${projectId}):`,
    ...Object.entries(counts).map(([col, count]) => `  ${col}: ${count} belge`),
    `  hesaplar: ${accountSummary
      .map(
        (a) =>
          `${a.email} (${a.isAdmin ? 'yönetici' : 'üye'}, ${a.status === 'created' ? 'açıldı' : 'zaten var'})`,
      )
      .join(', ')}`,
  ];
  if (images === null) {
    lines.push(`  görseller: klasör yok (${imagesDir}), atlandı`);
  } else if (images === 0) {
    lines.push(`  görseller: 0 dosya (${imagesDir} boş)`);
  } else if (images !== undefined) {
    lines.push(`  görseller: ${images} dosya`);
  }
  for (const line of lines) {
    log(line);
  }

  return { counts, accounts: accountSummary, images: images ?? 0 };
}

function loadDefaultConfig() {
  const thisDir = path.dirname(fileURLToPath(import.meta.url));
  const firebaseDir = path.resolve(thisDir, '..');
  const repoRoot = path.resolve(firebaseDir, '..');
  const firebaserc = readJson(path.join(firebaseDir, '.firebaserc'));
  const firebaseJson = readJson(path.join(firebaseDir, 'firebase.json'));
  const emulators = firebaseJson.emulators ?? {};

  return {
    projectId: firebaserc.projects?.default,
    host: emulators.firestore?.host ?? '127.0.0.1',
    firestorePort: emulators.firestore?.port,
    authPort: emulators.auth?.port,
    mockDir: path.join(repoRoot, 'assets', 'mock'),
    imagesDir: path.join(firebaseDir, 'demo', 'images'),
    storagePort: emulators.storage?.port,
    storageBucket: storageBucketFor(firebaserc.projects?.default),
  };
}

const isDirectRun =
  typeof process.argv[1] === 'string' &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isDirectRun) {
  try {
    const config = loadDefaultConfig();
    await seed(config);
  } catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    process.exit(typeof error?.exitCode === 'number' ? error.exitCode : 1);
  }
}
