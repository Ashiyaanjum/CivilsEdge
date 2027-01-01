# CivilsEdge — Product Completion Execution Plan

> Status: planning baseline. This document is not evidence that any feature is shipped.

## Delivery rules

1. Preserve the current Android application and its working flows. Implement behind small, reviewable changes.
2. Keep source modular: domain models, repositories/data sources, services, state/controllers and UI belong in separate files.
3. Never invent UPSC questions, answer keys, PYQ years, official sources or syllabus coverage. Every activated question must have traceable provenance and editorial approval.
4. Display actual validated counts. A topic with fewer than 50 approved questions must be labelled incomplete; do not pad it with unverified or duplicated content.
5. AI-generated and imported content stays in a review queue until checked. AI confidence is not a substitute for source verification.
6. Do not enable payment collection, public pricing, or quota purchases until legal, tax, refund, support and payment-provider decisions are approved.
7. A feature is complete only when implementation, automated tests, user-facing error/empty/offline states, documentation and CI evidence exist.

## Phase 0 — Establish a trustworthy baseline

- [ ] Confirm the default branch and current repository state.
- [ ] Run formatting, static analysis, unit/widget tests and Android debug build on a clean checkout.
- [ ] Capture current test/build results and identify pre-existing failures.
- [ ] Review open PRs and dependency updates; merge only after compatibility and CI checks.
- [ ] Add CI checks for formatting, analysis, tests and build artifacts without silently rewriting source during CI.
- [ ] Add a release evidence checklist: version, commit, workflow run, artifact, checksum, signing status and install test.

**Exit criteria:** repeatable green baseline on the default branch, with known failures documented rather than hidden.

## Phase 1 — Question-bank integrity and syllabus foundation

- [ ] Define versioned UPSC CSE syllabus entities: exam, paper, subject, topic and subtopic.
- [ ] Map questions to syllabus IDs; support custom topic selection.
- [ ] Enforce a minimum target of 50 approved, distinct questions per topic as a product target, not a fabricated guarantee.
- [ ] Preserve source title, canonical URL/reference, publication date, paper/year where applicable, licence/usage notes, reviewer and review timestamp.
- [ ] Separate official PYQs, verified PYQ-derived practice, original curated questions, AI drafts and third-party imports.
- [ ] Add robust duplicate review, answer-key validation and source-evidence checks.
- [ ] Add ingestion audit logs, retry-safe imports and safe database migrations.
- [ ] Build a content gap dashboard showing approved counts and missing coverage.

**Exit criteria:** no question can be labelled an authentic PYQ without verified official provenance; counts reflect approved unique records only.

## Phase 2 — Complete Prelims learning and assessment

- [ ] Complete GS and CSAT syllabus mapping and topic-wise practice.
- [ ] Add configurable full-length and sectional mock tests, timing, negative marking and review.
- [ ] Add question filters, bookmarks, incorrect-question revision and explanations.
- [ ] Add exam-mode resilience: resume, interruption handling and deterministic result calculation.
- [ ] Add tests for scoring, randomisation, option shuffling and persistence.

**Exit criteria:** tested GS/CSAT flows with coverage and scoring verified against known fixtures.

## Phase 3 — Notes, OCR and current affairs

- [ ] Add scanned-PDF/image OCR with explicit extraction preview and user confirmation.
- [ ] Keep original files local by default; expose clear storage and deletion controls.
- [ ] Add source discovery only from permitted feeds/APIs; record source and retrieval time.
- [ ] Connect current affairs to syllabus topics with human review and source links.
- [ ] Add background refresh with backoff, duplicate handling and offline states.

**Exit criteria:** extracted text is reviewable, source-attributed and never silently converted into approved questions.

## Phase 4 — Mains, Essay, Optional and Interview

- [ ] Mains GS I–IV answer workspace with question prompts, word limits, save/resume and rubric-based feedback.
- [ ] Essay planning, thesis, outline, draft and evaluation workflow.
- [ ] Optional-subject syllabus and content coverage, not just a catalogue.
- [ ] Interview/DAF profile preparation and structured mock interview practice.
- [ ] Keep AI feedback clearly distinguished from official evaluation.

**Exit criteria:** each exam component has complete navigation, usable learning workflows, persistence and tests.

## Phase 5 — Learning intelligence

- [ ] Adaptive study plan based on learner availability and syllabus status.
- [ ] Weak-area analysis based on sufficient attempt data.
- [ ] Flashcards and spaced-repetition scheduler.
- [ ] Grounded AI mentor that cites approved notes/content and admits when evidence is missing.
- [ ] Explain-this-to-me video studio only after a real provider/local rendering pipeline, consent, job lifecycle, quota enforcement and failure handling are implemented.

**Exit criteria:** recommendations are explainable, editable and tested; no placeholder feature is represented as live.

## Phase 6 — Offline, accounts and sync

- [ ] Versioned downloadable content packs with integrity checks.
- [ ] Offline notes, attempts, bookmarks and revision queues.
- [ ] Optional account and multi-device sync with conflict-safe merge.
- [ ] Encryption, backup/restore, data export/deletion and account/device controls.
- [ ] Clear offline, stale-data and sync-conflict indicators.

**Exit criteria:** airplane-mode and recovery tests pass; local data is not lost on failed sync.

## Phase 7 — Desktop and global readiness

- [ ] Validate Flutter desktop support and add Windows, macOS and Linux targets.
- [ ] Implement responsive desktop layouts and keyboard/mouse accessibility.
- [ ] Build signed/unsigned platform-appropriate packages and document signing.
- [ ] Test clean install, upgrade, uninstall and persistence on each supported OS.
- [ ] Add accessibility, localisation, performance, observability and privacy reviews.

**Exit criteria:** each claimed platform has CI build evidence and clean-install smoke-test evidence.

## Phase 8 — Security, operations and responsible monetisation

- [ ] Run dependency, secret and static security scans; publish an SBOM.
- [ ] Verify GitHub Actions and only then connect Jenkins/GitLab pipelines using least-privilege secrets.
- [ ] Add release provenance, checksums, rollback procedure and incident/support runbooks.
- [ ] Define premium entitlements and institutional tenancy without blocking core free learning.
- [ ] Complete terms, privacy, copyright, tax, refund and support requirements.
- [ ] Test payment integration in sandbox; live payments require explicit product-owner approval.

**Exit criteria:** security/release evidence is attached; no live payment or revenue claim without approved operations.

## Immediate next implementation slice

The first code slice should be a clean baseline and question-bank integrity work, because all later learning features depend on reliable syllabus IDs, provenance, validation and migration safety. Do not bulk-generate 50 questions per topic until the syllabus taxonomy, source policy and review process are in place.
