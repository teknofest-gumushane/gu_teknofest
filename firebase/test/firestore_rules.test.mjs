import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  setLogLevel,
  Timestamp,
  updateDoc,
  where,
} from 'firebase/firestore';

const PROJECT_ID = 'demo-gu-teknofest';
const ADMIN_UID = 'admin1';
const USER_UID = 'user1';
const FIXED_TIME = Timestamp.fromMillis(1_700_000_000_000);

// Sınır değerleri (packages/tf_data/lib/src/constants/limits.dart ile aynı)
const LIMITS = {
  nameMin: 2,
  nameMax: 50,
  classYearMax: 20,
  departmentMin: 2,
  departmentMax: 80,
  emailMax: 254,
  aboutMax: 1000,
  kvkkVersionMax: 20,
  shortTextMax: 120,
  longTextMax: 2000,
  tagsMaxCount: 10,
  displayOrderMax: 9999,
  statMax: 100000,
};

let testEnv;

function guestDb() {
  return testEnv.unauthenticatedContext().firestore();
}

function userDb() {
  return testEnv.authenticatedContext(USER_UID).firestore();
}

function adminDb() {
  return testEnv.authenticatedContext(ADMIN_UID).firestore();
}

function baseCreate(createdBy = ADMIN_UID) {
  return {
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    createdBy,
    isDeleted: false,
    deletedAt: null,
    deletedBy: null,
  };
}

function seededLive(createdBy = ADMIN_UID) {
  return {
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    createdBy,
    isDeleted: false,
    deletedAt: null,
    deletedBy: null,
  };
}

function seededDeleted(createdBy = ADMIN_UID) {
  return {
    createdAt: FIXED_TIME,
    updatedAt: FIXED_TIME,
    createdBy,
    isDeleted: true,
    deletedAt: FIXED_TIME,
    deletedBy: ADMIN_UID,
  };
}

function softDeletePayload(actorId = ADMIN_UID) {
  return {
    isDeleted: true,
    deletedAt: serverTimestamp(),
    deletedBy: actorId,
    updatedAt: serverTimestamp(),
  };
}

function restorePayload() {
  return {
    isDeleted: false,
    deletedAt: null,
    deletedBy: null,
    updatedAt: serverTimestamp(),
  };
}

function validClubInfoPayload(overrides = {}) {
  return {
    memberCount: 42,
    activeMemberCount: 30,
    projectCount: 6,
    isApplicationOpen: true,
    updatedAt: serverTimestamp(),
    ...overrides,
  };
}

function validApplicationPayload(overrides = {}) {
  return {
    firstName: 'Örnek',
    lastName: 'Başvuran',
    classYear: '2. Sınıf',
    department: 'Bilgisayar Mühendisliği',
    email: 'ornek@example.com',
    phone: '+905321234567',
    about: 'Teknofest projelerinde görev almak istiyorum.',
    kvkkAccepted: true,
    kvkkVersion: 'taslak',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    isDeleted: false,
    deletedAt: null,
    deletedBy: null,
    ...overrides,
  };
}

function makeEmailOfLength(totalLength) {
  const domain = '@example.com';
  const localLen = totalLength - domain.length;
  return `${'a'.repeat(localLen)}${domain}`;
}

function makeHttpsUrlOfLength(totalLength) {
  const prefix = 'https://example.com/';
  return `${prefix}${'x'.repeat(totalLength - prefix.length)}`;
}

const CONTENT_COLLECTIONS = [
  {
    name: 'projects',
    content: () => ({
      name: 'Örnek Proje',
      description: 'Örnek proje açıklaması',
      imagePath: 'projects/p1/kapak.jpg',
      tags: ['İHA', 'Yapay Zeka'],
      status: 'active',
      displayOrder: 1,
    }),
    updateField: () => ({ name: 'Güncel Proje', updatedAt: serverTimestamp() }),
    invalidUpdates: () => [
      { status: 'archived', updatedAt: serverTimestamp() },
      { name: 'a'.repeat(LIMITS.shortTextMax + 1), updatedAt: serverTimestamp() },
    ],
  },
  {
    name: 'events',
    content: () => ({
      name: 'Örnek Etkinlik',
      description: 'Örnek etkinlik açıklaması',
      eventTime: FIXED_TIME,
      location: 'Gümüşhane Üniversitesi',
      place: 'Konferans Salonu',
      images: [],
    }),
    updateField: () => ({ name: 'Güncel Etkinlik', updatedAt: serverTimestamp() }),
    invalidUpdates: () => [
      { eventTime: '2026-12-10T10:00:00Z', updatedAt: serverTimestamp() },
      { location: 'a'.repeat(LIMITS.shortTextMax + 1), updatedAt: serverTimestamp() },
    ],
  },
  {
    name: 'members',
    content: () => ({
      name: 'Örnek Üye',
      title: 'Kaptan',
      description: 'Kısa tanıtım',
      imagePath: 'members/m1/profil.jpg',
      displayOrder: 1,
      isActive: true,
    }),
    updateField: () => ({ title: 'Başkan Yardımcısı', updatedAt: serverTimestamp() }),
    invalidUpdates: () => [
      { isActive: 'evet', updatedAt: serverTimestamp() },
      { title: 'a'.repeat(LIMITS.shortTextMax + 1), updatedAt: serverTimestamp() },
    ],
  },
  {
    name: 'gallery',
    content: () => ({
      imagePath: 'gallery/g1/foto.jpg',
      title: 'Örnek Galeri',
      description: 'Galeri açıklaması',
      displayOrder: 1,
    }),
    updateField: () => ({ title: 'Güncel Başlık', updatedAt: serverTimestamp() }),
    invalidUpdates: () => [
      { imagePath: '', updatedAt: serverTimestamp() },
      { title: 'a'.repeat(LIMITS.shortTextMax + 1), updatedAt: serverTimestamp() },
    ],
  },
];

async function seedDoc(path, data) {
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), path), data);
  });
}

before(async () => {
  setLogLevel('error');
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync('firestore.rules', 'utf8'),
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await seedDoc(`admins/${ADMIN_UID}`, { createdAt: FIXED_TIME });
});

after(async () => {
  await testEnv.cleanup();
});

// ── 1. İçerik koleksiyonları (döngüyle ortak sözleşme) ─────────────────

for (const col of CONTENT_COLLECTIONS) {
  describe(`İçerik koleksiyonu: ${col.name}`, () => {
    beforeEach(async () => {
      await seedDoc(`${col.name}/live1`, { ...col.content(), ...seededLive() });
      await seedDoc(`${col.name}/del1`, { ...col.content(), ...seededDeleted() });
    });

    for (const [label, getDb] of [
      ['ziyaretçi', guestDb],
      ['yönetici olmayan kullanıcı', userDb],
    ]) {
      it(`${label}: isDeleted == false süzgeçli liste izinli, süzgeçsiz ve isDeleted == true reddedilir`, async () => {
        const db = getDb();
        await assertSucceeds(
          getDocs(
            query(collection(db, col.name), where('isDeleted', '==', false)),
          ),
        );
        await assertFails(getDocs(collection(db, col.name)));
        await assertFails(
          getDocs(
            query(collection(db, col.name), where('isDeleted', '==', true)),
          ),
        );
      });

      it(`${label}: canlı belgeyi get edebilir, silinmiş belgeyi get edemez`, async () => {
        const db = getDb();
        await assertSucceeds(getDoc(doc(db, col.name, 'live1')));
        await assertFails(getDoc(doc(db, col.name, 'del1')));
      });

      it(`${label}: create, update ve delete reddedilir`, async () => {
        const db = getDb();
        await assertFails(
          setDoc(doc(db, col.name, 'new1'), {
            ...col.content(),
            ...baseCreate(USER_UID),
          }),
        );
        await assertFails(
          updateDoc(doc(db, col.name, 'live1'), col.updateField()),
        );
        await assertFails(deleteDoc(doc(db, col.name, 'live1')));
      });
    }

    it('yönetici: geçerli create izinli; fazladan anahtar, başka createdBy ve istemci createdAt reddedilir', async () => {
      const db = adminDb();
      await assertSucceeds(
        setDoc(doc(db, col.name, 'new1'), { ...col.content(), ...baseCreate() }),
      );
      await assertFails(
        setDoc(doc(db, col.name, 'extra'), {
          ...col.content(),
          ...baseCreate(),
          extraField: 'yasak',
        }),
      );
      await assertFails(
        setDoc(doc(db, col.name, 'other-author'), {
          ...col.content(),
          ...baseCreate('otherAdmin'),
        }),
      );
      await assertFails(
        setDoc(doc(db, col.name, 'client-time'), {
          ...col.content(),
          ...baseCreate(),
          createdAt: FIXED_TIME,
        }),
      );
    });

    it('yönetici: içerik güncelleme izinli; değişmez alan, istemci saati, geçersiz değer/sınır ve silinmiş belge güncellemesi reddedilir', async () => {
      const db = adminDb();
      await assertSucceeds(
        updateDoc(doc(db, col.name, 'live1'), col.updateField()),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...col.updateField(),
          updatedAt: FIXED_TIME,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...col.updateField(),
          createdAt: serverTimestamp(),
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...col.updateField(),
          createdBy: 'otherAdmin',
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...col.updateField(),
          unexpected: true,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'del1'), col.updateField()),
      );
      for (const badUpdate of col.invalidUpdates()) {
        await assertFails(updateDoc(doc(db, col.name, 'live1'), badUpdate));
      }
    });

    it('yönetici: soft delete ve restore yalnızca geçerli durum geçişiyle ve sunucu zamanıyla izinli; hard delete reddedilir', async () => {
      const db = adminDb();
      // Geçersiz soft delete girişimleri
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), softDeletePayload('otherAdmin')),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...softDeletePayload(),
          deletedAt: FIXED_TIME,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...softDeletePayload(),
          ...col.updateField(),
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'del1'), softDeletePayload()),
      );
      // Canlı belgede soft-delete alanlarına geçersiz değer yazma girişimi
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...restorePayload(),
          deletedBy: ADMIN_UID,
        }),
      );

      // Geçerli soft delete
      await assertSucceeds(
        updateDoc(doc(db, col.name, 'live1'), softDeletePayload()),
      );

      // Geçersiz restore girişimleri
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...restorePayload(),
          deletedBy: ADMIN_UID,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...restorePayload(),
          deletedAt: FIXED_TIME,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...restorePayload(),
          updatedAt: FIXED_TIME,
        }),
      );
      await assertFails(
        updateDoc(doc(db, col.name, 'live1'), {
          ...restorePayload(),
          ...col.updateField(),
        }),
      );

      // Geçerli restore
      await assertSucceeds(
        updateDoc(doc(db, col.name, 'live1'), restorePayload()),
      );
      await assertFails(deleteDoc(doc(db, col.name, 'live1')));
    });

    it('yönetici: silinmiş belgeyi get edebilir ve isDeleted == true süzgeciyle listeleyebilir', async () => {
      const db = adminDb();
      await assertSucceeds(getDoc(doc(db, col.name, 'del1')));
      await assertSucceeds(
        getDocs(
          query(collection(db, col.name), where('isDeleted', '==', true)),
        ),
      );
    });
  });
}

// ── 2. İçerik tip ve sınır doğrulamaları ───────────────────────────────

describe('İçerik koleksiyonları: tip ve sınırlar', () => {
  it('projects: status, name, description, tags, displayOrder ve imagePath sınırları', async () => {
    const db = adminDb();
    const base = {
      name: 'Proje',
      description: 'Açıklama',
      tags: ['AI'],
      status: 'completed',
      displayOrder: 0,
      ...baseCreate(),
    };

    await assertSucceeds(setDoc(doc(db, 'projects', 'ok-completed'), base));
    await assertFails(
      setDoc(doc(db, 'projects', 'bad-status'), { ...base, status: 'archived' }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'empty-name'), { ...base, name: '' }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'blank-name'), { ...base, name: '   ' }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'projects', 'name-max'), {
        ...base,
        name: 'a'.repeat(LIMITS.shortTextMax),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'name-over'), {
        ...base,
        name: 'a'.repeat(LIMITS.shortTextMax + 1),
      }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'projects', 'desc-max'), {
        ...base,
        description: 'a'.repeat(LIMITS.longTextMax),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'desc-over'), {
        ...base,
        description: 'a'.repeat(LIMITS.longTextMax + 1),
      }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'projects', 'tags-max'), {
        ...base,
        tags: Array.from({ length: LIMITS.tagsMaxCount }, (_, i) => `t${i}`),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'tags-over'), {
        ...base,
        tags: Array.from({ length: LIMITS.tagsMaxCount + 1 }, (_, i) => `t${i}`),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'order-neg'), { ...base, displayOrder: -1 }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'projects', 'order-max'), {
        ...base,
        displayOrder: LIMITS.displayOrderMax,
      }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'order-over'), {
        ...base,
        displayOrder: LIMITS.displayOrderMax + 1,
      }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'projects', 'null-img'), { ...base, imagePath: null }),
    );
    await assertFails(
      setDoc(doc(db, 'projects', 'num-img'), { ...base, imagePath: 123 }),
    );
  });

  it('events: eventTime tipi ve metin sınırları', async () => {
    const db = adminDb();
    const base = {
      name: 'Etkinlik',
      description: 'Açıklama',
      eventTime: FIXED_TIME,
      location: 'Kampüs',
      place: 'Salon',
      ...baseCreate(),
    };

    await assertSucceeds(setDoc(doc(db, 'events', 'no-images'), base));
    await assertFails(
      setDoc(doc(db, 'events', 'empty-name'), { ...base, name: '' }),
    );
    await assertFails(
      setDoc(doc(db, 'events', 'name-over'), {
        ...base,
        name: 'a'.repeat(LIMITS.shortTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'events', 'desc-over'), {
        ...base,
        description: 'a'.repeat(LIMITS.longTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'events', 'bad-time'), {
        ...base,
        eventTime: '2026-12-10T10:00:00Z',
      }),
    );
    await assertSucceeds(
      setDoc(doc(db, 'events', 'max-fields'), {
        ...base,
        name: 'a'.repeat(LIMITS.shortTextMax),
        description: 'a'.repeat(LIMITS.longTextMax),
        location: 'a'.repeat(LIMITS.shortTextMax),
        place: 'a'.repeat(LIMITS.shortTextMax),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'events', 'loc-over'), {
        ...base,
        location: 'a'.repeat(LIMITS.shortTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'events', 'bad-images'), { ...base, images: 'degil' }),
    );
  });

  it('members: isActive tipi, sınırlar ve pasif canlı üyenin okunabilirliği (#66 §2)', async () => {
    const db = adminDb();
    const base = {
      name: 'Örnek Üye',
      title: 'Üye',
      displayOrder: 0,
      isActive: true,
      ...baseCreate(),
    };

    await assertSucceeds(setDoc(doc(db, 'members', 'minimal'), base));
    await assertSucceeds(
      setDoc(doc(db, 'members', 'inactive-live'), { ...base, isActive: false }),
    );
    await assertSucceeds(getDoc(doc(guestDb(), 'members', 'inactive-live')));
    await assertFails(
      setDoc(doc(db, 'members', 'empty-name'), { ...base, name: '' }),
    );
    await assertFails(
      setDoc(doc(db, 'members', 'name-over'), {
        ...base,
        name: 'a'.repeat(LIMITS.shortTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'members', 'bad-active'), { ...base, isActive: 'evet' }),
    );
    await assertFails(
      setDoc(doc(db, 'members', 'desc-over'), {
        ...base,
        description: 'a'.repeat(LIMITS.longTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'members', 'order-over'), {
        ...base,
        displayOrder: LIMITS.displayOrderMax + 1,
      }),
    );
  });

  it('gallery: imagePath zorunluluğu (eksik/boş/boşluk reddi) ve sınırlar', async () => {
    const db = adminDb();
    const base = {
      imagePath: 'gallery/g1/foto.jpg',
      title: 'Başlık',
      displayOrder: 0,
      ...baseCreate(),
    };

    await assertSucceeds(setDoc(doc(db, 'gallery', 'minimal'), base));
    await assertFails(
      setDoc(doc(db, 'gallery', 'missing-img'), {
        title: 'Başlık',
        displayOrder: 0,
        ...baseCreate(),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'gallery', 'empty-img'), { ...base, imagePath: '' }),
    );
    await assertFails(
      setDoc(doc(db, 'gallery', 'blank-img'), { ...base, imagePath: '   ' }),
    );
    await assertFails(
      setDoc(doc(db, 'gallery', 'title-over'), {
        ...base,
        title: 'a'.repeat(LIMITS.shortTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'gallery', 'desc-over'), {
        ...base,
        description: 'a'.repeat(LIMITS.longTextMax + 1),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'gallery', 'order-neg'), { ...base, displayOrder: -1 }),
    );
  });
});

// ── 3. clubInfo ────────────────────────────────────────────────────────

describe('clubInfo kuralları', () => {
  it('clubInfo/main yokken yalnızca yönetici oluşturabilir; ziyaretçi ve normal kullanıcı reddedilir', async () => {
    await assertFails(
      setDoc(doc(guestDb(), 'clubInfo', 'main'), validClubInfoPayload()),
    );
    await assertFails(
      setDoc(doc(userDb(), 'clubInfo', 'main'), validClubInfoPayload()),
    );
    await assertSucceeds(
      setDoc(doc(adminDb(), 'clubInfo', 'main'), validClubInfoPayload()),
    );
  });

  describe('mevcut clubInfo/main üzerinde', () => {
    beforeEach(async () => {
      await seedDoc('clubInfo/main', {
        memberCount: 25,
        activeMemberCount: 20,
        projectCount: 5,
        isApplicationOpen: true,
        updatedAt: FIXED_TIME,
      });
    });

    it('ziyaretçi ve normal kullanıcı main belgesini get edebilir; other get, list, update ve delete reddedilir', async () => {
      for (const db of [guestDb(), userDb()]) {
        await assertSucceeds(getDoc(doc(db, 'clubInfo', 'main')));
        await assertFails(getDoc(doc(db, 'clubInfo', 'other')));
        await assertFails(getDocs(collection(db, 'clubInfo')));
        await assertFails(
          updateDoc(doc(db, 'clubInfo', 'main'), {
            memberCount: 99,
            updatedAt: serverTimestamp(),
          }),
        );
        await assertFails(deleteDoc(doc(db, 'clubInfo', 'main')));
      }
    });

    it('yönetici main belgesini güncelleyebilir; other oluşturma, list, fazladan anahtar, sınır dışı sayı ve delete reddedilir', async () => {
      const db = adminDb();
      await assertSucceeds(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({
            memberCount: LIMITS.statMax,
            activeMemberCount: 0,
            projectCount: LIMITS.statMax,
          }),
        ),
      );
      await assertFails(
        setDoc(doc(db, 'clubInfo', 'other'), validClubInfoPayload()),
      );
      await assertFails(getDocs(collection(db, 'clubInfo')));
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ extraKey: 1 }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ memberCount: -1 }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ projectCount: LIMITS.statMax + 1 }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ updatedAt: FIXED_TIME }),
        ),
      );
      await assertFails(deleteDoc(doc(db, 'clubInfo', 'main')));
    });

    it('iletişim alanları: beşi yokken ve geçerli değerlerle izinli; http://, tip hatası, bozuk e-posta ve 121 karakter reddedilir', async () => {
      const db = adminDb();
      await assertSucceeds(
        setDoc(doc(db, 'clubInfo', 'main'), validClubInfoPayload()),
      );
      await assertSucceeds(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({
            contactEmail: 'ornek@example.com',
            instagramUrl: 'https://instagram.com/ornek',
            whatsappUrl: 'https://chat.whatsapp.com/ornek',
            youtubeUrl: 'https://youtube.com/@ornek',
            linkedinUrl: makeHttpsUrlOfLength(LIMITS.shortTextMax),
            nsosyalUrl: 'https://nsosyal.com/ornek',
          }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ instagramUrl: 'http://instagram.com/ornek' }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ instagramUrl: 5 }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ contactEmail: 'ornek' }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({
            linkedinUrl: makeHttpsUrlOfLength(LIMITS.shortTextMax + 1),
          }),
        ),
      );
      await assertFails(
        setDoc(
          doc(db, 'clubInfo', 'main'),
          validClubInfoPayload({ nsosyalUrl: 'http://nsosyal.com/ornek' }),
        ),
      );
    });
  });
});

// ── 4. applications ────────────────────────────────────────────────────

describe('applications kuralları', () => {
  beforeEach(async () => {
    await seedDoc('clubInfo/main', {
      memberCount: 25,
      activeMemberCount: 20,
      projectCount: 5,
      isApplicationOpen: true,
      updatedAt: FIXED_TIME,
    });
  });

  it('başvurular açıkken ziyaretçi geçerli (about dahil ve about olmadan) başvuru oluşturabilir', async () => {
    const db = guestDb();
    await assertSucceeds(
      setDoc(doc(db, 'applications', 'app1'), validApplicationPayload()),
    );
    const withoutAbout = validApplicationPayload();
    delete withoutAbout.about;
    await assertSucceeds(setDoc(doc(db, 'applications', 'app2'), withoutAbout));
  });

  it('isApplicationOpen false iken ya da clubInfo/main yokken başvuru oluşturma reddedilir', async () => {
    const db = guestDb();
    await seedDoc('clubInfo/main', {
      memberCount: 25,
      activeMemberCount: 20,
      projectCount: 5,
      isApplicationOpen: false,
      updatedAt: FIXED_TIME,
    });
    await assertFails(
      setDoc(doc(db, 'applications', 'closed'), validApplicationPayload()),
    );

    await testEnv.clearFirestore();
    await assertFails(
      setDoc(doc(db, 'applications', 'no-club'), validApplicationPayload()),
    );
  });

  it('her metin sınırının iki yanı (ad, soyad, bölüm, sınıf, e-posta, about)', async () => {
    const db = guestDb();

    // Ad ve soyad: 1 / boşluk / 2 / 50 / 51
    await assertFails(
      setDoc(
        doc(db, 'applications', 'fn-1'),
        validApplicationPayload({ firstName: 'A' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'fn-blank'),
        validApplicationPayload({ firstName: '   ' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'ln-1'),
        validApplicationPayload({ lastName: 'A' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'fn-2'),
        validApplicationPayload({ firstName: 'Al', lastName: 'Ak' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'fn-50'),
        validApplicationPayload({
          firstName: 'a'.repeat(LIMITS.nameMax),
          lastName: 'b'.repeat(LIMITS.nameMax),
        }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'fn-51'),
        validApplicationPayload({ firstName: 'a'.repeat(LIMITS.nameMax + 1) }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'ln-51'),
        validApplicationPayload({ lastName: 'b'.repeat(LIMITS.nameMax + 1) }),
      ),
    );

    // Bölüm: 1 / 2 / 80 / 81
    await assertFails(
      setDoc(
        doc(db, 'applications', 'dep-1'),
        validApplicationPayload({ department: 'B' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'dep-2'),
        validApplicationPayload({ department: 'BM' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'dep-80'),
        validApplicationPayload({
          department: 'd'.repeat(LIMITS.departmentMax),
        }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'dep-81'),
        validApplicationPayload({
          department: 'd'.repeat(LIMITS.departmentMax + 1),
        }),
      ),
    );

    // Sınıf: 0 / 20 / 21
    await assertFails(
      setDoc(
        doc(db, 'applications', 'cy-0'),
        validApplicationPayload({ classYear: '' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'cy-20'),
        validApplicationPayload({ classYear: '2'.repeat(LIMITS.classYearMax) }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'cy-21'),
        validApplicationPayload({
          classYear: '2'.repeat(LIMITS.classYearMax + 1),
        }),
      ),
    );

    // E-posta: 254 / 255 ve biçim
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'em-254'),
        validApplicationPayload({ email: makeEmailOfLength(LIMITS.emailMax) }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'em-255'),
        validApplicationPayload({
          email: makeEmailOfLength(LIMITS.emailMax + 1),
        }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'em-bad'),
        validApplicationPayload({ email: 'ornek' }),
      ),
    );

    // About: 1000 / 1001
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'ab-1000'),
        validApplicationPayload({ about: 'x'.repeat(LIMITS.aboutMax) }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'ab-1001'),
        validApplicationPayload({ about: 'x'.repeat(LIMITS.aboutMax + 1) }),
      ),
    );
  });

  it('telefon biçimi, ortak alan hileleri ve KVKK doğrulamaları', async () => {
    const db = guestDb();

    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'ph-ok'),
        validApplicationPayload({ phone: '+905321234567' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'ph-no-cc'),
        validApplicationPayload({ phone: '05321234567' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'ph-short'),
        validApplicationPayload({ phone: '+90532123456' }),
      ),
    );

    // Ortak alan hileleri
    await assertFails(
      setDoc(
        doc(db, 'applications', 'deleted-true'),
        validApplicationPayload({ isDeleted: true }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'with-createdBy'),
        validApplicationPayload({ createdBy: USER_UID }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'extra-field'),
        validApplicationPayload({ extra: 'yasak' }),
      ),
    );

    // KVKK doğrulamaları
    await assertFails(
      setDoc(
        doc(db, 'applications', 'kvkk-false'),
        validApplicationPayload({ kvkkAccepted: false }),
      ),
    );
    const withoutKvkkAccepted = validApplicationPayload();
    delete withoutKvkkAccepted.kvkkAccepted;
    await assertFails(
      setDoc(doc(db, 'applications', 'kvkk-missing'), withoutKvkkAccepted),
    );

    const withoutKvkkVersion = validApplicationPayload();
    delete withoutKvkkVersion.kvkkVersion;
    await assertFails(
      setDoc(doc(db, 'applications', 'kvkk-ver-missing'), withoutKvkkVersion),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'kvkk-ver-empty'),
        validApplicationPayload({ kvkkVersion: '' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'kvkk-ver-blank'),
        validApplicationPayload({ kvkkVersion: '   ' }),
      ),
    );
    await assertSucceeds(
      setDoc(
        doc(db, 'applications', 'kvkk-ver-max'),
        validApplicationPayload({
          kvkkVersion: 'v'.repeat(LIMITS.kvkkVersionMax),
        }),
      ),
    );
    await assertFails(
      setDoc(
        doc(db, 'applications', 'kvkk-ver-over'),
        validApplicationPayload({
          kvkkVersion: 'v'.repeat(LIMITS.kvkkVersionMax + 1),
        }),
      ),
    );
  });

  it('okuma, güncelleme ve silme: ziyaretçi/kullanıcı okuyamaz; yönetici listeler, geçerli soft delete/restore yapar ama içeriği değiştiremez ve silemez', async () => {
    await seedDoc('applications/app1', {
      firstName: 'Örnek',
      lastName: 'Başvuran',
      classYear: '2. Sınıf',
      department: 'Bilgisayar Mühendisliği',
      email: 'ornek@example.com',
      phone: '+905321234567',
      kvkkAccepted: true,
      kvkkVersion: 'taslak',
      createdAt: FIXED_TIME,
      updatedAt: FIXED_TIME,
      isDeleted: false,
      deletedAt: null,
      deletedBy: null,
    });

    for (const db of [guestDb(), userDb()]) {
      await assertFails(getDoc(doc(db, 'applications', 'app1')));
      await assertFails(getDocs(collection(db, 'applications')));
      await assertFails(
        updateDoc(doc(db, 'applications', 'app1'), softDeletePayload(USER_UID)),
      );
      await assertFails(deleteDoc(doc(db, 'applications', 'app1')));
    }

    const db = adminDb();
    await assertSucceeds(getDoc(doc(db, 'applications', 'app1')));
    await assertSucceeds(getDocs(collection(db, 'applications')));
    await assertFails(
      updateDoc(doc(db, 'applications', 'app1'), {
        firstName: 'Değişmiş',
        updatedAt: serverTimestamp(),
      }),
    );
    await assertFails(
      updateDoc(doc(db, 'applications', 'app1'), softDeletePayload('otherAdmin')),
    );
    await assertFails(
      updateDoc(doc(db, 'applications', 'app1'), restorePayload()),
    );
    await assertSucceeds(
      updateDoc(doc(db, 'applications', 'app1'), softDeletePayload()),
    );
    await assertFails(
      updateDoc(doc(db, 'applications', 'app1'), {
        ...restorePayload(),
        deletedBy: ADMIN_UID,
      }),
    );
    await assertSucceeds(
      updateDoc(doc(db, 'applications', 'app1'), restorePayload()),
    );
    await assertFails(deleteDoc(doc(db, 'applications', 'app1')));
  });
});

// ── 5. admins ──────────────────────────────────────────────────────────

describe('admins kuralları', () => {
  it('kişi yalnızca kendi belgesini get edebilir (yokken de); başkasınınki, list ve tüm yazımlar (kendi uid dahil) reddedilir', async () => {
    const adminSnap = await assertSucceeds(
      getDoc(doc(adminDb(), 'admins', ADMIN_UID)),
    );
    assert.equal(adminSnap.exists(), true);

    const missingSelfSnap = await assertSucceeds(
      getDoc(doc(userDb(), 'admins', USER_UID)),
    );
    assert.equal(missingSelfSnap.exists(), false);

    await assertFails(getDoc(doc(guestDb(), 'admins', ADMIN_UID)));
    await assertFails(getDoc(doc(userDb(), 'admins', ADMIN_UID)));
    await assertFails(getDoc(doc(adminDb(), 'admins', USER_UID)));
    // Kendi uid'i ile yetki yükseltme denemesi
    await assertFails(
      setDoc(doc(userDb(), 'admins', USER_UID), { createdAt: serverTimestamp() }),
    );

    for (const db of [guestDb(), userDb(), adminDb()]) {
      await assertFails(getDocs(collection(db, 'admins')));
      await assertFails(
        setDoc(doc(db, 'admins', 'newAdmin'), { createdAt: serverTimestamp() }),
      );
      await assertFails(
        updateDoc(doc(db, 'admins', ADMIN_UID), { updatedAt: serverTimestamp() }),
      );
      await assertFails(deleteDoc(doc(db, 'admins', ADMIN_UID)));
    }
  });
});

// ── 6. Bilinmeyen koleksiyon ───────────────────────────────────────────

describe('Bilinmeyen koleksiyonlar', () => {
  it('okuma ve yazma herkes için reddedilir', async () => {
    await seedDoc('bilinmeyen/doc1', { a: 1 });

    for (const db of [guestDb(), userDb(), adminDb()]) {
      await assertFails(getDoc(doc(db, 'bilinmeyen', 'doc1')));
      await assertFails(getDocs(collection(db, 'bilinmeyen')));
      await assertFails(setDoc(doc(db, 'bilinmeyen', 'doc2'), { a: 2 }));
      await assertFails(updateDoc(doc(db, 'bilinmeyen', 'doc1'), { a: 3 }));
      await assertFails(deleteDoc(doc(db, 'bilinmeyen', 'doc1')));
    }
  });
});
