# e-Ngaji Smart — API Surface (MVP)

Auth:
- POST /auth/email/signin {email,password} -> session token
- POST /auth/email/signup {email,password,name,role,consent?}
- POST /auth/otp/send {phone,email} -> otp
- POST /auth/otp/verify {token,otp}
- POST /auth/google -> oauth callback

Users:
- GET /users/{id}
- PATCH /users/{id} (profile, role updates by admin)

Quran Content:
- GET /quran/juz/{juz}/ayat/{ayat}
- GET /quran/search?q=

Audio Submissions:
- POST /submissions (audio upload, metadata)
- GET /submissions/{id}/result

Classes & Teachers:
- CRUD /classes
- POST /classes/{id}/join

Payments:
- POST /payments/create-subscription
- POST /payments/webhook

Processing Queue (async):
- POST /jobs/voice-processing -> enqueues STT+alignment job

Auth & Security: JWT / Firebase tokens; RBAC enforced via custom claims.
