# Mimari

Kuralların kısa hali [`CLAUDE.md`](../CLAUDE.md) içindedir; bu belge yapıyı ve nedenlerini açıklar.
Kararların kaynağı: [`decisions.md`](decisions.md).

## 1. Katmanlar

```
features/  ──►  product/  ──►  core/  ──►  tf_data
    │                                        ▲
    └────────────────────────────────────────┘
```

Ok "import eder" demektir. Tersi yasaktır.

| Katman | Ne içerir | Neyi import edebilir |
|---|---|---|
| `lib/features/<f>/` | Bir yüzün ekranları ve view model'leri | `product`, `core`, `tf_data` |
| `lib/product/` | Tema token'ları, ikonlar, yönlendirme, ortak widget'lar, extension ve mixin'ler | `core`, `tf_data` |
| `lib/core/` | Başlatma, DI, ortam, hata/log, oturum, sabitler | `tf_data` |
| `packages/tf_data/` | Modeller, sonuç ve hata tipleri, servisler, repository'ler | yalnızca Firebase SDK ve Dart |

**Kompozisyon kökü** bu kuralın bilinçli istisnasıdır; parçaları birbirine bağlayan yer burasıdır:
`lib/main.dart`, `lib/core/bootstrap/*`, `lib/core/di/project_dependency.dart`,
`lib/core/env/app_environment.dart`, `lib/product/navigation/*`.

## 2. Klasör yapısı

```
gu_teknofest/
├── CLAUDE.md  CONTRIBUTING.md
├── .claude/                      settings.json, launch.json, skills/, agents/
├── .github/                      workflows/ci.yml, ISSUE_TEMPLATE/ (görev, hata, öneri), PULL_REQUEST_TEMPLATE.md
├── docs/                         ekip-rehberi, analiz, architecture, decisions, packages, token-map
├── firebase/                     firebase.json, .firebaserc, firestore.rules, storage.rules, firestore.indexes.json, package.json, seed/, test/ (D-40, D-43)
├── tool/                         betikler (emulators.sh, seed_emulator.sh, dev.sh …; tool/README.md)
├── assets/
│   ├── README.md                 logo ve yazı tipi notları
│   ├── fonts/                    Inter (400, 500, 600)
│   ├── images/                   logo.png
│   ├── icons/                    SVG ikonlar (ilk SVG ikonla birlikte oluşturulur)
│   └── mock/                     club_info.json, projects.json, events.json, members.json, gallery.json, admin_accounts.json
├── packages/tf_data/
│   └── lib/
│       ├── tf_data.dart          dışa açılan tek dosya
│       └── src/
│           ├── constants/        koleksiyon, alan, depolama yolu, limit, önbellek
│           ├── core/             FirebaseResult, hata sözlükleri, sayfalama, önbellek, saat, soft delete
│           ├── models/           admin_session, club_info, project, event, event_image, member, gallery_item, join_application
│           ├── repositories/     <alan>_repository (arayüz), mock_<alan>_repository, firebase_<alan>_repository
│           ├── services/         firestore, auth, storage, firebase_backend
│           └── utils/            json_converters, retry_policy, login_throttle
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart     flutterfire configure üretir, commit edilir (D-37)
│   ├── core/
│   │   ├── bootstrap/            app_bootstrap.dart, firebase_bootstrap.dart, tf_app.dart
│   │   ├── constants/            app_constants.dart, app_durations.dart, firebase_constants.dart
│   │   ├── di/                   project_dependency.dart, project_dependency_mixin.dart, app_provider_mixin.dart
│   │   ├── env/                  app_environment.dart
│   │   ├── error/                app_logger.dart, app_error_handler.dart
│   │   └── session/              session_view_model.dart, session_state.dart
│   ├── product/
│   │   ├── theme/                tf_colors, tf_spacing, tf_radius, tf_sizes, tf_typography, tf_shadows,
│   │   │                         tf_gradients, tf_motion, tf_breakpoints, tf_theme, tf_theme_extension
│   │   ├── icon/                 tf_icons.dart, tf_icon.dart
│   │   ├── image/                image_source_view_model.dart, image_source_state.dart (D-29);
│   │   │                         yükleme: image_file_picker, image_upload_view_model, image_upload_state,
│   │   │                         image_upload_error(_x), image_batch_entry (D-46)
│   │   ├── extension/            *_x.dart (güncel liste klasörde)
│   │   ├── form/                 form_field_error.dart
│   │   ├── mixin/                external_link_mixin, form_validation_mixin
│   │   ├── navigation/           app_router.dart, admin_redirect.dart, deferred_route_view.dart, not_found_view.dart, routes/ (app_routes, admin_routes)
│   │   └── widget/               tf_*.dart (ortak widget'lar; güncel liste klasörde)
│   ├── features/
│   │   ├── landing/
│   │   │   ├── provider/         bölüm başına view_model + state (bölümler yazıldıkça)
│   │   │   └── view/             landing_view.dart, landing_section_id.dart, mixin/, section/, widget/
│   │   ├── auth/
│   │   │   ├── provider/         admin_login_view_model.dart, admin_login_state.dart
│   │   │   └── view/             admin_login_view.dart, mixin/admin_login_mixin.dart
│   │   └── admin/                (gecikmeli tek kütüphane: `admin_views.dart`)
│   │       ├── admin_views.dart  yalnızca export; router bu tek kütüphaneyi gecikmeli yükler (D-04)
│   │       ├── shell/            admin_destination.dart, view/ (admin_shell, admin_page_frame, widget/)
│   │       ├── dashboard/        provider/ admin_dashboard_{view_model,state}.dart, view/
│   │       ├── events/           view/ admin_events_view.dart, admin_event_form_view.dart (#67)
│   │       ├── members/          view/ admin_members_view.dart, admin_member_form_view.dart (#68)
│   │       ├── projects/         view/ admin_projects_view.dart, admin_project_form_view.dart (#69)
│   │       ├── gallery/          view/ admin_gallery_view.dart, admin_gallery_item_form_view.dart (#70)
│   │       ├── applications/     view/ admin_applications_view.dart, admin_application_detail_view.dart (#72)
│   │       └── settings/         view/ admin_settings_view.dart (#71)
│   └── l10n/                     app_tr.arb
└── test/                         flutter_test_config.dart, helpers/, fakes/, core/, product/,
                                  features/, data/
```

Admin klasörü kuralı: `lib/features/admin/` tek bir feature'dır (D-03), ancak bir ekran alt klasörü (`events`, `members`, …) başka bir ekran alt klasörünü import etmez; yalnızca `shell/` klasörünü import edebilir. İki ekranın ortak ihtiyacı `lib/product/` katmanına çıkar.

Görselleri `TfNetworkImage` kendi `product/image/` view model'iyle çözer (`D-29`); sahte veri kipinde gerçek görsel dosyası bulunmadığından yoldan türetilen renkte, üstünde başlığı yazan bir kutu çizilir (`D-28`).

## 3. Veri akışı

```
view ──watch──► view model ──► repository arayüzü ──► mock_*   (assets/mock/*.json)        arayüz fazı
                                                  └─► firebase_* ──► service ──► Firebase   backend fazı
```

- Hangi uygulamanın kaydedileceğini `lib/core/di/project_dependency.dart` belirler ve bunu
  `AppEnvironment`'a (`--dart-define=ENV=mock | emulator | prod`) bakarak yapar:
  - `ENV=mock`: tüm repository'ler sahtedir (`assets/mock/*.json`). `MockImageUploadRepository` dosya
    yüklemeden geçerli bir `StoragePaths` yolu üretir; `MockImageUrlRepository` bunu renkli kutuya
    (D-28) çözer.
  - `ENV=emulator`: beş içerik repository'si (`ClubInfo`, `Project`, `Event`, `Member`, `Gallery`),
    `JoinApplicationRepository` (#75), `AuthRepository` (#73), `ImageUrlRepository` ve
    `ImageUploadRepository` (D-46, #101) yerel emülatöre bağlı Firebase uygulamalarıyla kaydedilir
    (`FirebaseImageUrlRepository`, `FirebaseImageUploadRepository`); ~~yalnızca `ImageUrlRepository`
    (D-46 uygulama görevi) şimdilik sahte kalır.~~ → görseller de Firebase'dedir. `FirebaseBackend` verilmezse `StateError` atar.
  - `ENV=prod`: gerçek Firebase projesine (`gu-teknofest`, D-37) bağlanır ve `emulator` ile aynı
    Firebase repository'lerini kaydeder (#76); ~~`ImageUrlRepository` D-46 uygulama görevine kadar
    sahte kalır.~~ → görsel çözme ve yükleme de Firebase Storage uygulamalarıyladır (#101).
    `FirebaseBackend` verilmezse `StateError` atar.
- Ekran ve view model kodu hangi uygulamanın çalıştığını bilmez. Backend'e geçiş bu yüzden ekran
  kodunu değiştirmez (D-26).
- Her repository çağrısı `FirebaseResult<T, E>` döner; istisna fırlatılmaz. View model iki dalı da
  `switch` ile ele alır.

## 4. Genel sayfa (landing)

Tek sayfadır. `LandingView` bölümleri dikey sırayla dizer; her bölüm kendi view model'ini izler.

```
LandingView
├── LandingHeader          yapışkan üst bar; ≥1024 px'te linkler, altında hamburger
├── LandingDrawer          <1024 px çekmece menü
├── HeroSection
├── AboutSection
├── ProjectsSection
├── EventsSection
├── GallerySection
├── TeamSection
├── SocialsSection
└── LandingFooter
```

- Menü öğeleri rota değiştirmez; `LandingViewMixin` içindeki bölüm anahtarlarıyla ilgili bölüme kaydırır.
- Bölüm kimlikleri tek yerde tanımlıdır: `LandingSectionId` (`hero`, `about`, `projects`, `events`,
  `gallery`, `team`, `socials`).
- Her bölüm `TfSectionFrame` ile başlar; başlığını kendi düzeninde çizen hero başlıksız çerçeveyi
  (`TfSectionFrame.bare`: zemin, desen, süsleme, iç boşluk, en fazla genişlik) kullanır (D-51).
  İçeriği yazılmamış bölüm `TfComingSoon` gösterir.

## 5. Responsive

| Ad | Genişlik | Kullanım |
|---|---|---|
| mobil | < 640 px | tek sütun |
| tablet | 640 – 1023 px | iki sütun; hamburger menü |
| masaüstü | ≥ 1024 px | üç sütun; üst barda linkler |

İçerik genişliği en fazla 1152 px (`TfSizes.contentMaxWidth`). Değerler `TfBreakpoints` içindedir;
ekran kodu `context.isMobile / isTablet / isDesktop` kullanır.

## 6. Yönlendirme

| Adres | Ekran | Durum |
|---|---|---|
| `/` | `LandingView` | var |
| `/admin/login` | `AdminLoginView` (gecikmeli, kabuksuz) | var |
| `/admin` | `AdminDashboardView` (gecikmeli, `AdminShell`) | var |
| `/admin/events` | `AdminEventsView` | yer tutucu (#67) |
| `/admin/events/new` | `AdminEventFormView()` | yer tutucu (#67) |
| `/admin/events/:id/edit` | `AdminEventFormView(id:)` | yer tutucu (#67) |
| `/admin/members` | `AdminMembersView` | yer tutucu (#68) |
| `/admin/members/new` | `AdminMemberFormView()` | yer tutucu (#68) |
| `/admin/members/:id/edit` | `AdminMemberFormView(id:)` | yer tutucu (#68) |
| `/admin/projects` | `AdminProjectsView` | yer tutucu (#69) |
| `/admin/projects/new` | `AdminProjectFormView()` | yer tutucu (#69) |
| `/admin/projects/:id/edit` | `AdminProjectFormView(id:)` | yer tutucu (#69) |
| `/admin/gallery` | `AdminGalleryView` | yer tutucu (#70) |
| `/admin/gallery/:id/edit` | `AdminGalleryItemFormView(id:)` | yer tutucu (#70) |
| `/admin/applications` | `AdminApplicationsView` | yer tutucu (#72) |
| `/admin/applications/:id` | `AdminApplicationDetailView(id:)` | yer tutucu (#72) |
| `/admin/settings` | `AdminSettingsView` | yer tutucu (#71) |
| diğer | `NotFoundView` | var |

## 7. Arayüz fazından backend fazına

1. `tf_data` içinde `firebase_<alan>_repository` uygulamaları yazılır: beş içerik repository'si (#64),
   `FirebaseAuthRepository` (#73) ve `FirebaseJoinApplicationRepository` (#75) tamamlandı.
2. `firebase/` altında güvenlik kuralları, indeksler, kural testleri (#66) ve emülatör tohumlaması
   (#74) eklendi.
3. Köke `firebase_core` ve `firebase_app_check` eklendi; `app_bootstrap.dart` `ENV=emulator`
   (D-40, #61) ve `ENV=prod` (D-37, #81) için Firebase'i başlatır, `prod` ortamında reCAPTCHA v3
   ile App Check'i etkinleştirir (D-16, D-45, #75).
4. `project_dependency.dart` `ENV=emulator` ve `ENV=prod` ortamlarında içerik, oturum ve başvuru
   repository'lerini Firebase uygulamalarıyla kaydeder (#73, #75, #76). ~~Görsel depolama
   (`ImageUrlRepository` / Firebase Storage) D-46 kapsamında ayrı görevde uygulanır.~~ → Görsel çözme
   (`FirebaseImageUrlRepository`) ve yükleme (`FirebaseImageUploadRepository`) Firebase Storage'a
   bağlıdır (D-46, #101).

Ekran, view model ve test kodu bu geçişte değişmez.
