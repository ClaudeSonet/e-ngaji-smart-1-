# Firestore Schema (draft)

Collections (top-level):
- users/{userId}
  - name, email, role (admin|teacher|student|parent), createdAt, language, parentId, photoUrl

- courses/{courseId}
  - title, description, curriculum[], levels[], ownerId

- classes/{classId}
  - name, teacherId, studentIds[], schedule, materials[]

- quran/juz/{juz}/ayat/{ayatId}
  - arabicText, transliteration, translation:{id,en,ar}, tafsir:{kemenag,ibn_katsir}, audioUrls[]

- submissions/{submissionId}
  - userId, lessonId, audioUrl, status(pending/processed), result{score,errors,timestamps}

- gamification/{userId}
  - xp, coins, badges[], achievements[], history

- analytics/events/{eventId}
  - userId, eventType, metadata, ts

Security rules: role-based access via customClaims; users can read quran but submissions restricted to owner + teacher.
