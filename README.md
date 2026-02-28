# e-Ngaji Smart — Platform Pembelajaran Al-Qur'an Digital

## Ringkasan Proyek
**e-Ngaji Smart** adalah platform pembelajaran Al-Qur'an berbasis mobile (iOS & Android) dengan teknologi AI untuk analisis tajwid dan pembelajaran progresif. Mendukung 4 peran akun (Admin, Guru, Murid, Orang Tua) dengan fitur gamifikasi, tracking hafalan, dan sertifikat digital.

### Target
- **Users:** Anak, remaja, dewasa (1M scalability)
- **Languages:** Indonesia, English, Arabic
- **Features:** Konten Qur'an lengkap, AI voice scoring, live classes, dashboard guru, parent monitoring, gamifikasi

---

## Arsitektur Sistem

### Tech Stack
- **Frontend:** Flutter (iOS + Android single codebase)
- **Backend:** Firebase (Auth, Firestore, Storage) + Cloud Functions (Node.js)
- **AI/ML:** Google Speech-to-Text + Tajwid Rule Engine (future: fine-tuned phoneme classifier)
- **Real-time:** Firestore Streams + FCM Push Notifications
- **Payments:** Stripe + Midtrans (Indonesia) + Apple/Google In-App
- **Video:** Zoom SDK / Jitsi integration

### Infrastructure
```
Flutter App (Android/iOS)
    ↓
Firebase Auth + Firestore + Storage
    ↓
Cloud Functions (audio processing)
    ↓
Google Speech-to-Text API
```

---

## Project Structure

```
flutter_application_1/
├── lib/
│   ├── main.dart                          # App entry, routes, theme
│   ├── screens/                           # UI screens
│   │   ├── enhanced_login_screen.dart    # 5-tab auth (Email, Google, Apple, OTP, Biometric)
│   │   ├── quran_viewer.dart             # Juz/ayat display with audio
│   │   ├── record_submission.dart        # Audio recording & upload
│   │   ├── submission_results_screen.dart # Real-time score & feedback
│   │   ├── teacher_dashboard.dart        # Guru class management
│   │   ├── parental_consent_screen.dart  # Child account consent flow
│   │   └── admin_debug_screen.dart       # Admin tools (seeding, testing)
│   ├── services/
│   │   ├── firebase_auth_service.dart         # Email, Google, Apple, OTP auth
│   │   ├── biometric_service.dart             # Fingerprint/Face ID
│   │   ├── firestore_service.dart             # Quran & submission CRUD
│   │   ├── storage_service.dart               # Audio file upload
│   │   ├── quran_data_service.dart            # Quran seeding & search
│   │   ├── submission_results_service.dart    # Results streaming
│   │   └── parental_consent_service.dart      # Child consent tracking
│   └── config/
│       └── firebase_emulator_config.dart  # Local emulator setup
│
├── functions/                             # Cloud Functions (Node.js)
│   ├── index.js                           # Main exports (auth, API endpoints)
│   ├── src/audioProcessor.js              # Audio processing pipeline
│   ├── package.json                       # Dependencies (firebase, @google-cloud/speech)
│   └── .firebaserc                        # Firebase project config
│
├── test/
│   ├── unit_tests.dart                    # Auth, Firestore, Quran services
│   └── widget_tests.dart                  # UI component tests
│
├── docs/
│   ├── PRD_MVP.md                         # Product Requirements Document
│   ├── api_spec.md                        # API endpoints spec
│   ├── firestore_schema.md                # Database schema
│   ├── ml_plan.md                         # ML/tajwid detection plan
│   ├── stage1_auth_security.md           # Auth implementation details
│   ├── stage2_seeder.md                   # Data seeding documentation
│   ├── stage3_cloud_functions.md         # Audio processing pipeline
│   ├── stage4_testing_deployment.md      # Testing & deployment guide
│   ├── firebase_emulator_setup.md        # Local development
│   ├── deployment_guide.md                # iOS/Android release
│   └── roadmap.md                         # Long-term roadmap (6-24 months)
│
├── pubspec.yaml                           # Flutter dependencies
├── android/                               # Android native config
├── ios/                                   # iOS native config
├── .github/workflows/ci_cd.yml           # GitHub Actions CI/CD
└── README.md                              # This file
```

---

## Fitur Utama

### 1. Autentikasi (Stage 1 ✓)
- ✅ Email/Password registration & login
- ✅ Google Sign-In via OAuth
- ✅ Apple Sign-In (iOS)
- ✅ OTP verification (SMS/Firebase Phone Auth)
- ✅ Biometric (Fingerprint/Face ID)
- ✅ Parental consent for children (<18 years)

### 2. Konten Al-Qur'an (Stage 2 ✓)
- ✅ 30 juz digital lengkap (seeded to Firestore)
- ✅ Tajwid berwarna (warna harakat)
- ✅ Multi-bahasa: Indonesia, English, Arabic
- ✅ Tafsir: Kemenag & Ibn Katsir
- ✅ Audio murottal dari berbagai qari
- ✅ Search by keyword/ayat number

### 3. AI Voice Scoring (Stage 3 ✓)
- ✅ Audio recording dengan `record` package
- ✅ Upload ke Firebase Storage
- ✅ Firestore trigger → Cloud Function
- ✅ Google Speech-to-Text (Arabic)
- ✅ Tajwid error detection (harakat, ghunnah, idgham, ikhfa, iqlab)
- ✅ Automatic scoring (0-100)
- ✅ Real-time result display via Stream

### 4. Learning Paths
- ☐ Iqro 1-6 progression
- ☐ Tahsin dasar + advanced
- ☐ Tahfidz tracker (daily targets, progress graphs)
- ☐ Tartil program
- ☐ Unlock levels based on scores

### 5. Teacher Features
- ✅ Dashboard kelas (skeleton)
- ☐ Upload materi (PDF, video, audio)
- ☐ Penilaian manual/otomatis
- ☐ Jadwal kelas live (Zoom/Jitsi integration)
- ☐ Absensi digital
- ☐ Laporan perkembangan siswa

### 6. Parent Monitoring
- ✅ Parental consent system
- ☐ Monitor child progress
- ☐ Weekly reports
- ☐ Screen time controls
- ☐ Notifications for milestones

### 7. Gamification
- ☐ Points, XP, badges
- ☐ Achievements & milestones
- ☐ Leaderboards
- ☐ Daily quests
- ☐ Reward shop (redeemable coins)

### 8. Testing & Deployment (Stage 4 ✓)
- ✅ Unit tests (Firestore, Auth, Quran services)
- ✅ Widget tests (UI components)
- ✅ Firebase Emulator for local dev
- ✅ CI/CD pipeline (GitHub Actions)
- ✅ Deployment guides (iOS & Android)

---

## Quick Start

### Prerequisites
- Flutter SDK 3.11+
- Node.js 14+ (for Cloud Functions)
- Firebase CLI
- Xcode (Mac, for iOS)
- Android Studio / SDK (for Android)

### 1. Clone & Setup
```bash
# Clone project
git clone <repo>
cd flutter_application_1

# Install Flutter dependencies
flutter pub get

# Configure Firebase
flutterfire configure --project=<your-firebase-project-id>
```

### 2. Local Development (with Emulator)
```bash
# Start Firebase Emulator Suite
firebase emulators:start --import=./emulator-data --export-on-exit

# In another terminal, run Flutter app
flutter run

# Access Firestore UI
# http://localhost:4000/firestore
```

### 3. Test Auth & Seeding
```bash
# In app admin panel (/admin):
# - Click "Seed Quran Data (Juz 1-2)"
# - Test search, view results in Firestore UI
# - Try different auth methods (Email, Google, OTP)
```

### 4. Test Recording & AI Scoring
```bash
# In app:
# - Login
# - Tap "Setoran" button
# - Record 5-10 seconds of recitation
# - Upload → Watch real-time results
# - See score, errors, recommendations
```

### 5. Run Tests
```bash
# Unit tests
flutter test test/unit_tests.dart

# Widget tests
flutter test test/widget_tests.dart

# All tests
flutter test
```

---

## Deployment

### Android
```bash
# Generate signing key (one-time)
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Update android/key.properties with paths

# Build App Bundle for Google Play
flutter build appbundle --release

# Upload to Google Play Console
```

### iOS
```bash
# Update version in pubspec.yaml

# Configure signing in Xcode
open ios/Runner.xcworkspace
# Set team, display name, permissions, signing certificate

# Build for App Store
flutter build ios --release

# Upload via App Store Connect
```

See [deployment_guide.md](docs/deployment_guide.md) for detailed steps.

---

## Documentation

| Document | Purpose |
|----------|---------|
| [PRD_MVP.md](docs/PRD_MVP.md) | Product requirements & MVP scope |
| [api_spec.md](docs/api_spec.md) | Backend API endpoints |
| [firestore_schema.md](docs/firestore_schema.md) | Database schema |
| [ml_plan.md](docs/ml_plan.md) | ML/AI implementation plan |
| [stage1_auth_security.md](docs/auth_security_stage1.md) | Auth detailed docs |
| [stage2_seeder.md](docs/stage2_seeder.md) | Quran data initialization |
| [stage3_cloud_functions.md](docs/stage3_cloud_functions.md) | Audio processing pipeline |
| [stage4_testing_deployment.md](docs/stage4_testing_deployment.md) | Testing & release |
| [firebase_emulator_setup.md](docs/firebase_emulator_setup.md) | Local dev setup |
| [deployment_guide.md](docs/deployment_guide.md) | iOS/Android release |
| [roadmap.md](docs/roadmap.md) | Long-term features (6-24 months) |

---

## Roadmap

### MVP (Current - 3 months)
- ✅ Auth (all methods)
- ✅ Quran viewer & search
- ✅ AI voice scoring (rule-based)
- ✅ Recording & submission
- ✓ Teacher dashboard (skeleton)
- Testing & deployment ready

### Phase 2 (Months 4-6)
- [ ] Iqro 1-6 learning paths
- [ ] Advanced ML (phoneme classifier, on-device inference)
- [ ] Marketplace guru (paid classes)
- [ ] Leaderboards & advanced gamification
- [ ] Automated certificates

### Phase 3 (Months 7-12)
- [ ] VR Masjid experience
- [ ] AI Ustadz Chatbot (fiqih Q&A)
- [ ] Community features (discussion forums)
- [ ] Blockchain-backed digital hafidz certification
- [ ] International expansion (more languages)

---

## API Overview

### Firebase Authentication
- Email/Password auth
- Google OAuth
- Apple OAuth
- Phone OTP
- Biometric (local only)

### Firestore Endpoints (via SDK)
- `submissions/{id}` — Recording submissions with results
- `quran/juz_*/ayat/*` — Al-Qur'an content
- `users/{id}` — User profiles
- `classes/{id}` — Teacher classes
- `parental_consents/{id}` — Child consent records

### Cloud Functions
- `POST /api/enqueue` — Queue audio job
- `GET /api/health` — Health check
- `onCreate submissions` — Auto-trigger processing
- `onSchedule 24h` — Cleanup old submissions

See [api_spec.md](docs/api_spec.md) for full details.

---

## Performance & Scaling

### MVP Target
- **Users:** Up to 1M registered
- **DAU:** 50-100K daily active
- **Submissions/day:** 10-50K (avg. 10-30s each = ~200-300 compute hours)
- **Cost:** ~$150-300/day during peak usage

### Optimization (Implemented)
- Audio compression (m4a @ 64kbps)
- Batch Firestore writes
- CDN for static assets
- Cloud Functions autoscaling
- Query indexing

### Future (Phase 2+)
- On-device ML inference (TFLite)
- Caching layer (Redis)
- Elasticsearch for full-text search
- Dedicated ML inference cluster

---

## Security & Privacy

### Auth Security
- Firebase auth best practices
- OTP via SMS verification
- Biometric data never stored (device keystore only)
- Custom JWT tokens for API calls

### Data Protection
- Firestore rules (role-based access)
- Encryption in transit (TLS)
- Encryption at rest (Firebase default)
- Parental consent for minors
- Data export & deletion rights (GDPR-like)

### Compliance
- Privacy Policy (required before launch)
- Terms of Service
- GDPR compliance (for EU users)
- COPPA compliance (children <13)
- IAMAI rating (India)

---

## Troubleshooting

### Common Issues

**Emulator won't start:**
```bash
lsof -i :8080  # Check port usage
firebase emulators:stop
firebase emulators:start --clear-on-exit
```

**App crashes on Firebase init:**
```bash
flutterfire configure
rm -rf build/
flutter run
```

**Cloud Functions not triggering:**
```bash
firebase functions:log  # Check errors
firebase emulators:stop && firebase emulators:start
```

**Tests failing:**
```bash
flutter pub get --offline
flutter test --verbose
```

See [stage4_testing_deployment.md](docs/stage4_testing_deployment.md) for more troubleshooting.

---

## Contributing

1. Create feature branch: `git checkout -b feature/your-feature`
2. Make changes & test: `flutter test`
3. Push & create PR
4. CI/CD checks (GH Actions) must pass
5. Code review & merge

---

## Team & Support

- **Product Owner:** [Contact info]
- **Tech Lead:** [Contact info]
- **Support:** [Contact email/Slack]

---

## License

[Choose appropriate license: MIT, Apache 2.0, etc.]

---

## Acknowledgments

- Flutter team for amazing SDK
- Firebase for real-time infrastructure
- Google Cloud for Speech-to-Text API
- Islamic community for guidance & feedback

---

**Last Updated:** February 26, 2026  
**Version:** 1.0.0 (MVP Ready)

# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
