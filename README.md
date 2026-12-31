# UPSC Quiz Master

Android-first Flutter app for UPSC Civil Services Prelims preparation.

## Included in this build
- Material 3 navy/white interface with system light/dark theme.
- 20 built-in original practice questions with explanations and subject filters.
- Online question bank with searchable paginated public records and a local cache for offline viewing.
- Previous-year paper catalogue with PDF links when supplied by the data source.
- Direct links to UPSC's official previous-exam archive and the National Digital Library of India Prelims archive.
- Local notes library: upload PDF, DOCX, PPTX, TXT, JPG, JPEG and PNG files; files are copied to app-private storage and can be opened or deleted.
- Online question records are kept separate from the built-in starter practice set.

## Important limitations
- The online bank depends on the third-party public API and currently loads a bounded first batch; it does not guarantee every historical question is indexed.
- Verify all questions and answer keys against official UPSC papers and keys.
- Notes upload and local storage are implemented. OCR, handwriting recognition, document text extraction, AI question generation from notes, detailed answer history, mock exams, spaced repetition and backup/restore are not implemented yet. Attempted and correct totals are persisted locally. Online bank responses are cached on-device after a successful refresh.
- Network access is required to refresh online question data. Uploaded notes remain on the device.

## Data sources
- UPSC official previous exam details: https://www.upsc.gov.in/previous-exam-details/?q=Civil+Services
- National Digital Library of India Prelims archive: https://test.ndl.iitkgp.ac.in/cd_document/upsc_cs/upsc_cse/01_prelim_root
- Cortex Desk open data endpoints: https://cortexdesk.in/open (credit the provider and check its current content licence before redistribution).

## Build
GitHub Actions builds and tests the Android APK on pushes to main. The artifact is named `upsc-quiz-master-android-apk`.

## Source structure

The Flutter source is organised by responsibility:

```text
lib/
  app/                  Application shell, navigation and theme
  core/
    constants/          Shared API and archive endpoints
    theme/              Brand colour tokens
  data/
    models/             Typed domain models and starter question data
  features/
    dashboard/          Landing page and study shortcuts
    notes/              Local study-file import and management
    practice/           Offline multiple-choice practice
    progress/           Session progress summary
    question_bank/      Online paper and question catalogue
  shared/
    widgets/            Reusable presentation components
  main.dart             Minimal application entry point
```

Feature screens own their presentation and feature-specific behaviour. Shared models, endpoint constants and theme values live outside the screens so they can be reused and tested independently. New functionality should follow the same structure rather than expanding the entry point.

## DevOps and release automation

- `.github/workflows/android-ci.yml`: pull-request and main-branch CI for formatting, static analysis, tests and a debug APK.
- `.github/workflows/android-apk.yml`: existing downloadable APK build workflow.
- `.github/workflows/android-release.yml`: signed release APK and Play-ready AAB workflow, with optional draft upload to a selected Play track.
- `.github/dependabot.yml`: weekly GitHub Actions and Dart/Flutter dependency update checks.
- `docs/ANDROID_RELEASE.md`: signing setup, GitHub secrets, versioning and Play Console release procedure.
- `docs/PLAY_STORE_LISTING.md`: store copy and asset checklist.
- `PRIVACY_POLICY.md`: privacy policy draft that must be completed and hosted publicly before Play submission.

See [Android release documentation](docs/ANDROID_RELEASE.md) before creating a signed release. Never commit signing keys or service-account credentials.
