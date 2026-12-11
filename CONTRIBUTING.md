# Katkı Rehberi

Akışın kısa hali bu sayfadadır. İlk kez başlıyorsan ya da yapay zekâ aracını (Claude Code) hiç
kullanmadıysan önce [`docs/ekip-rehberi.md`](docs/ekip-rehberi.md)'yi oku: kurulum, mimari ve bir özelliği
yapay zekâ ile baştan sona geliştirme adım adım orada. Kuralların tamamı [`CLAUDE.md`](CLAUDE.md) içindedir.

## Kurulum

Gerekenler: Flutter 3.50.0 (Dart 3.14), git, Chrome.

```bash
git clone https://github.com/teknofest-gumushane/gu_teknofest.git
```

```bash
cd gu_teknofest && bash tool/setup.sh
```

`setup.sh` bağımlılıkları kurar, kodu üretir ve commit öncesi denetimi (git hook) kurar.

## Çalıştırma

```bash
bash tool/dev.sh
```

Site Chrome'da sahte veriyle açılır. Firebase hesabı ya da ayarı gerekmez.
VS Code kullanıyorsan F5 de aynı şeyi yapar.

### Emülatör ve kural testi kurulumu (backend fazı)

Sahte veri kipi (`bash tool/dev.sh`) ve ara kontroller (`--fast` / `--static`) için aşağıdakilerin
hiçbiri gerekmez. Yerel Firebase emülatörlerini (`ENV=emulator`) ve tam kalite kapısının `rules`
adımını (`bash tool/quality_gate.sh`; Firestore ve Storage kural testleri, Firestore, Auth ve Storage
emülatörlerinde) çalıştıracaksan kur (D-40, D-43):

- Node.js 22 (LTS)
- Java JDK 21 (Temurin — emülatörler Java üzerinde çalışır)
- Firebase CLI: `npm i -g firebase-tools`
- Kural testi bağımlılıkları: `npm ci --prefix firebase`

Çalıştırma (iki ayrı terminalde):

```bash
bash tool/emulators.sh               # 1. terminal: Firestore, Auth, Storage ve arayüz (http://127.0.0.1:4000)
bash tool/seed_emulator.sh           # 2. terminal: örnek veriyi, test hesaplarını ve demo görsellerini yükle (tekrar çalıştırılabilir)
bash tool/dev.sh --env emulator      # 2. terminal: uygulamayı emülatöre bağlı aç
```

Emülatördeki test hesapları sahte veri kipindekilerle aynıdır ve tek kaynak olarak
`assets/mock/admin_accounts.json` dosyasında durur (bir yönetici, bir yönetici olmayan hesap).
Proje kapakları, galeri ve geçmiş etkinlik görselleri `firebase/demo/images/` altındadır; klasör
yapısı Storage yoluyla aynıdır ve tohumlama bunları Storage emülatörüne yükler. Fotoğraflar
yalnız CC0 / kamu malı lisanslıdır; kaynak, yazar ve lisans `firebase/demo/KAYNAKLAR.md`
içinde listelenir. Yeni görsel eklerken JSON'daki yolla aynı adı kullan ve listeyi güncelle.
Yalnızca güvenlik kuralı ve tohumlama testlerini çalıştırmak için: `(cd firebase && npm test)`.

Emülatör verisi `firebase/emulator-data/` altına kaydedilir ve git'e girmez; temiz başlangıç
için `bash tool/emulators.sh --no-import` kullanılır. Gerçek Firebase hesabı gerekmez (D-40).

### Gizli değerler ve `.env.prod`

reCAPTCHA site anahtarı gibi ortam değerleri depoya **hiçbir zaman commit edilmez** (D-45).
Canlı (`ENV=prod`) derleme veya çalıştırma yapacaksan kökteki şablonu kopyalayıp değerleri
yerelde doldur:

```bash
cp .env.example .env.prod
```

`.env.prod` `.gitignore` ile yok sayılır (`tool/dev.sh --env prod` ve `tool/build_web.sh`
dosya varsa `--dart-define-from-file=.env.prod` olarak okur; yoksa App Check kapalı uyarısıyla
devam eder). `mock` ve `emulator` kiplerinde bu dosya okunmaz.

### Gerçek proje (`ENV=prod`)

- **Erişim:** Gerçek Firebase projesi (`gu-teknofest`, Firestore konumu `europe-west3`, D-37)
  kulübün kurumsal Google hesabındadır ve erişim proje sahibindedir. Günlük geliştirme ve testler
  `ENV=mock` ya da `ENV=emulator` ile yapılır; gerçek projeye erişim gerekmez.
- **`.env.prod`:** reCAPTCHA v3 site anahtarı proje sahibinden güvenli yolla alınır ve yerelde
  `.env.example`'dan kopyalanan `.env.prod` dosyasına yazılır; depoya, issue'ya ya da sohbete
  yazılmaz (D-45).
- **`--project prod` kuralı:** `firebase/.firebaserc` varsayılanı `demo-gu-teknofest` olarak
  kalır; gerçek projeye giden her komut yalnızca proje sahibinin açık onayıyla `--project prod`
  bayrağıyla çalıştırılır (`cd firebase && firebase deploy --only firestore:rules,firestore:indexes --project prod`).
- **Tohumlama ve ilk yönetici:** `tool/seed_emulator.sh` güvenlik kilidiyle yalnızca `demo-`
  projelerine yazar, gerçek projeye çalıştırılmaz. İlk yönetici hesabı ve `admins/<uid>` belgesi
  Firebase konsolundan eklenir; KVKK aydınlatma metni yer tutucu olduğu sürece canlıda
  `clubInfo/main.isApplicationOpen` `false` tutulur (D-41).

### Üye fotoğrafı silme talebi (KVKK)

Admin panelinde üye fotoğrafı yalnızca "üyenin açık rızası alındı" kutusu işaretliyken seçilir; onay
saklanmaz. "Görseli kaldır" fotoğrafı sitede gizler (`imagePath: null`), dosya Storage'da kalır.
Uygulama kodunda dosya silme yoktur (D-10, D-47); bu yüzden üye fotoğraf dosyasının da silinmesini
isterse tek yol elle silmedir:

1. Talep proje sahibine iletilir (üyenin adı ve üye kimliği; kimlik admin panelindeki düzenleme
   adresinde, `/admin/members/<üye kimliği>/edit`).
2. Önce admin panelinde üyenin fotoğrafı kaldırılıp kaydedilir; böylece sitede kırık görsel kalmaz.
3. Proje sahibi Firebase konsolu → Storage → `members/<üye kimliği>/` altındaki dosyaları siler.
4. Silmeyi kimin yaptığı ve tarih kulüp kaydına geçer.

## Akış: issue → dal → PR

Her iş bir issue ile başlar, kendi dalında yürür ve bir PR ile `main`'e girer.

1. **Issue:** GitHub'da "New issue" → **Görev** şablonu. Bir görev = bir kişi = bir PR.
   Var olan bir görevi alıyorsan issue'ya yorum yazıp üzerine aldığını belirt.
2. **Dal:** `main`'den, adı `<tür>/<issue-no>-<kısa-ad>`:

   ```bash
   git switch main && git pull --ff-only origin main && git switch -c feat/12-projeler-bolumu
   ```

   Türler: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`. Küçük harf, tire, Türkçe karaktersiz.
3. **Çalış:** kod üreten bir şey değiştiyse (`@riverpod`, rota, model, ARB) `bash tool/codegen.sh`.
   Ara kontrol: `bash tool/quality_gate.sh --fast`.
4. **Kapı:** `bash tool/quality_gate.sh` — yeşil olmalı.
5. **PR:** dalı push'la ve `main`'e PR aç; şablonu doldur, `Closes #12` yaz.

   ```bash
   git push -u origin feat/12-projeler-bolumu
   ```

6. **İnceleme:** CI (`Kalite kapısı`) yeşil olmalı; ayrı onay şartı yok, PR'ı proje sahibi inceler. Yorumları yeni commit'lerle karşıla;
   PR açıldıktan sonra `git push --force` ve `git rebase` yok. `main` ilerlediyse `git merge origin/main`.
7. **Birleştirme:** squash ile, **yalnızca proje sahibi** tarafından (`main` korumalıdır; başkasında birleştirme düğmesi
   çalışmaz, D-36). Sonra:

   ```bash
   git switch main && git pull --ff-only origin main && git branch -d feat/12-projeler-bolumu
   ```

`main`'e doğrudan commit ya da push yapılamaz: dal korumalıdır ve proje sahibi dahil herkes PR açar (D-36).

## Bir bölüme başlarken

Genel sayfanın her bölümü `lib/features/landing/view/section/` altında bir dosyadır ve şu an
"yakında gelecek" yazısını gösterir. Bir bölümü yazmak için:

1. `docs/analiz.md`'de o bölümün tarifini oku.
2. Bölüm dosyasında `TfComingSoon` yerine gerçek içeriği yaz; çerçeve (`TfSectionFrame`) kalır.
3. Veri gerekiyorsa `lib/features/landing/provider/` altına view model ve state ekle; veriyi `tf_data`'daki
   repository'den al.
4. Metinleri `lib/l10n/app_tr.arb`'ye ekle; renk, boşluk ve ölçü için token kullan (`docs/token-map.md`).
5. Test yaz (`test/features/landing/`).

İki kişi aynı dosyaya dokunmasın: bir bölüm = bir kişi. Satır eklenen ortak dosyalar (ARB, ikon ve ölçü
kayıtları, `docs/token-map.md`, `packages/tf_data/lib/tf_data.dart`, `docs/architecture.md`) bunun
dışındadır (D-31).

## Commit ve PR başlığı

Conventional Commits, açıklama Türkçe. PR squash ile birleştiği için PR başlığı `main`'deki commit mesajı olur:

```
feat(landing): projeler bölümüne etiket filtresi ekle
fix(header): çekmece menü kapanınca odağı geri ver
docs: token tablosuna yeni gölgeyi ekle
```

## Sık karşılaşılanlar

| Belirti | Çözüm |
|---|---|
| Analyze "dosya bulunamadı" ya da `part` hatası veriyor | `bash tool/codegen.sh` |
| Commit durdu, "kalite kapısı kırmızı" yazıyor | Çıktıdaki ilk hatayı düzelt; biçimlendirme ise `dart format lib test packages` |
| PR'da CI kırmızı | Actions sekmesinde başarısız adımı aç; yerelde `bash tool/quality_gate.sh --check-format` ile yeniden üret |
| Dalın `main`'in gerisinde, çakışma var | `git merge origin/main`, çakışmayı çöz, `bash tool/codegen.sh`, kapıyı çalıştır |
| Hardcode denetimi sayı ya da renge takıldı | `docs/token-map.md`'deki token'ı kullan; yoksa token'ı ekle |
| Bilinçli bir istisna gerekiyor | Satıra `// ignore-hardcode: <gerekçe>` yaz |

Betiklerin tamamı ve bayrakları: [`tool/README.md`](tool/README.md).
