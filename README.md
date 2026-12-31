# UPSC Quiz Master

Android-first Flutter application evolving into a complete UPSC Civil Services preparation platform: Prelims, Mains, Essay, Optional-subject framework and Interview.

## Current build status

The existing APK is an early foundation, not the completed 2.0 product. It still bundles only 20 curated starter questions. The all-exam 2.0 scope is documented in [docs/UPSC_CSE_2.0_ARCHITECTURE.md](docs/UPSC_CSE_2.0_ARCHITECTURE.md). Do not interpret roadmap items as already shipped.

## Included in this build
- Material 3 navy/white interface with system light/dark theme.
- Dedicated Current Affairs & News tab with The Hindu RSS headlines, UPSC syllabus-topic filters, source attribution and original-article links. Times of India is linked directly pending permission for third-party RSS display.
- 20 built-in curated practice questions with explanations and subject filters; curated items are not labelled as UPSC PYQs.
- Dynamic question-bank engine with randomised question and option order, persistent attempts, bookmarks, and revision selection.
- Quiz completion summary now reports correct, incorrect, unanswered, estimated negative marks/net score, and topic-level weak-area signals.
- Dynamic question-bank foundation with a versioned SQLite store, source metadata, review queue, duplicate checks, bookmarks, attempt history, randomised practice, timed mock tests and incorrect-question revision.
- Public online question records can be imported as pending-review drafts; user-selected HTTPS reports can be used to generate source-attributed question drafts.
- TXT, MD and CSV notes can be used as evidence for local Ollama / OpenAI-compatible AI question drafts.
- Previous-year paper catalogue with PDF links when supplied by the data source.
- Direct links to UPSC's official previous-exam archive and the National Digital Library of India Prelims archive.
- Local notes library: upload PDF, DOCX, PPTX, TXT, JPG, JPEG and PNG files; files are copied to app-private storage and can be opened or deleted.
- Online question records are kept separate from the built-in starter practice set.

## Important limitations
- The news feed depends on publisher RSS availability and network access. The Times of India RSS terms restrict third-party aggregation/display, so TOI is opened as a direct source link until written permission is obtained. The Hindu headlines/excerpts are attributed and linked to the original articles.
- The online bank depends on the third-party public API and currently loads a bounded first batch; it does not guarantee every historical question is indexed.
- Verify all questions and answer keys against official UPSC papers and keys.
- Notes upload and local storage support PDF, DOCX, PPTX, TXT and images. Evidence extraction and AI draft generation currently support TXT, MD and CSV only; PDF/Office extraction and image OCR remain future work. AI generation requires a reachable OpenAI-compatible endpoint (Ollama is supported). Drafts and public records require manual review before activation. Automatic current-affairs discovery, background generation and semantic duplicate checks are not yet implemented. The initial curated pool is 20 questions, so topics do not yet meet the 50-question target. The all-exam 2.0 architecture is a staged implementation plan; Mains, Essay, Optional and Interview workflows are not yet shipped. The app shows actual validated counts.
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

See [Module 14 question-bank design and current gaps](docs/MODULE_14_QUESTION_BANK.md) and [Android release documentation](docs/ANDROID_RELEASE.md) before creating a signed release. Never commit signing keys or service-account credentials.

### Complete preparation platform roadmap
The 2.0 product architecture now includes the complete Prelims, Mains, Essay, Optional and Interview preparation scope; syllabus learning and skill trainers; study planning; readiness analytics distinct from syllabus completion; interactive map and reference explorers; a grounded AI mentor; and an **Explain-this-to-me video studio**. Learners will be able to describe a confusing topic or question and request a simple vertical explainer in anime/cartoon, motion-graphics, whiteboard, infographic, map-animation or other styles, with language and duration choices, captions, source references, script preview and a follow-up quiz. Video generation is a planned feature, not yet shipped. Its full learner journey, anime/cartoon and other visual styles, source-grounding, script/storyboard preview, asynchronous rendering, local/cloud options, privacy/cost consent, captions, retry/cancel behaviour and post-video quizzes are specified in [the explainer video studio specification](docs/EXPLAINER_VIDEO_STUDIO.md). The complete product plan also covers syllabus learning, Prelims GS/CSAT, authentic PYQs, Mains answer writing, Essay, Optional, Interview, current affairs, skill trainers, maps/reference explorers, study planner, revision, AI mentor and evidence-based readiness analytics. See [the product architecture](docs/UPSC_CSE_2.0_ARCHITECTURE.md).

## Confirmed product decisions

- English and Hindi are the first product languages.
- UPSC CSE is the first full exam track; State PSC support will use separately verified state/commission profiles.
- The optional-subject selector has a bilingual catalogue covering general and literature choices. Catalogue availability does not imply that all subject lessons or PYQs have shipped.
- Strong offline support is required for downloaded content, notes, attempts, bookmarks, revision and local progress. News refresh, cloud AI and video rendering need connectivity.

The bilingual optional-subject domain model and searchable catalogue are implemented under `lib/features/learning/domain/`, with tests in `test/optional_subject_catalogue_test.dart`. The remaining bilingual UI, State PSC profile workflows and offline pack/sync implementation are still in progress.

## Appearance and personalization

The app now includes a persistent appearance panel with System, Light and Dark display modes and five selectable colour palettes (Navy & Gold, Sage, Terracotta, Plum and Ocean). Preferences are stored locally on the device and restored at launch. The logo and content styling remain separate from the selected accent palette.
