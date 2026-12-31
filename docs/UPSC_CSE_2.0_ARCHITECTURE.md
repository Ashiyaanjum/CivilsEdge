# UPSC Quiz Master 2.0 — Product Architecture

## Product decision

Scope: complete UPSC Civil Services Examination preparation — Prelims, Mains, Essay, Optional-subject preparation framework, and Personality Test / Interview preparation. This is a learning and practice product; it does not promise selection or a first-attempt result.

## Product principles

1. **In-app first:** papers, question text, explanations, notes, results and revision remain inside the app. External links are reserved for provenance, official verification and legal source attribution.
2. **Authenticity is explicit:** an authentic PYQ must retain exam, year, paper, question identifier where available, official source and answer-key provenance. Curated, AI-generated and current-affairs questions must never be labelled as PYQs.
3. **Evidence before activation:** imported and AI-generated content enters a review queue. Only editorially validated questions are available in scored tests.
4. **Random but reproducible:** each attempt gets a fresh random question order and independently shuffled options. Persist the attempt seed/order and option mapping so review and analytics remain correct.
5. **No false completeness:** show actual counts per subject/topic/year/paper. Never claim 50 questions or complete PYQ coverage unless the database actually contains that many validated records.
6. **Offline-capable:** downloaded/approved question packs, saved notes, attempts and analytics work without network access. Sync and content updates are optional.
7. **Modular Flutter code:** separate domain models, repositories, ingestion adapters, exam engines, analytics and presentation. No monolithic screen or source file.

## Information architecture

### Prelims
- GS Paper I: 100 questions, 200 marks, 120 minutes.
- CSAT Paper II: 80 questions, 200 marks, 120 minutes; qualifying threshold 33%.
- UPSC marking: GS +2 / -2⁄3; CSAT +2.5 / -5⁄6; unanswered 0.
- Full paper, year-wise PYQ, subject-wise, topic-wise, sectional, daily and custom tests.
- Question palette, answered/unanswered/review states, timer, submit confirmation and auto-submit.
- Results: score, correct, incorrect, unanswered, negative marks, accuracy, time, topic/subject breakdown and answer explanations.

### Mains
- GS I: Indian Heritage and Culture, History, Geography and Society.
- GS II: Constitution, Polity, Governance, Social Justice and International Relations.
- GS III: Economy, Agriculture, Science & Technology, Environment, Disaster Management and Internal Security.
- GS IV: Ethics, Integrity and Aptitude, including case studies.
- Answer-writing workspace with question, word-count target, timer, saved drafts, self-evaluation rubric, model answer/reference points and progress history.
- Essay practice: themes, timed writing, outline, draft, rubric-based self-review and saved attempts.
- Optional subjects: configurable catalogue and syllabus tracker; question/answer content added only with source and editorial review.

### Interview
- DAF/profile-based preparation workspace, issue briefs, situational questions, mock interview sessions, answer notes and reflection rubric.
- No automated personality or selection prediction.

### Shared learning
- Complete syllabus learning centre: beginner-to-advanced explanations, key concepts, examples, mind maps, flowcharts, topic prerequisites and subject cross-links.
- Learning-state tracking: not started, learning, practising, completed, revision due and mastered. Completion requires assessment evidence, not merely opening a lesson.
- Skill-development studio: analytical and critical thinking, reading comprehension, logical reasoning, quantitative aptitude, memory/retention, answer writing, time management, decision-making and interview communication.
- Interactive India and world map learning: physical geography, rivers, mountains, national parks, resources, borders, countries, capitals, international organisations and current geopolitical locations.
- Reference explorers: constitutional articles and amendments, landmark judgments, Acts and laws, government schemes, ministries, reports, indices, Budget and Economic Survey.
- Personal study planner with daily/weekly/monthly targets, reminders, streaks, study-time logs and adaptive schedule adjustments.
- Dedicated AI UPSC mentor grounded in verified content, syllabus, notes and attempt history.
- **Explain-this-to-me video studio:** learners describe or paste a topic, question, concept or doubt they did not understand and request a simple explainer video.
- Subject → topic → subtopic syllabus navigator.
- PYQ archive embedded in the app reader / imported local content catalogue.
- Dedicated Current Affairs & News tab. The Hindu RSS headline/excerpt feeds are attributed, filtered by UPSC syllabus area, and linked to original articles. Times of India is provided as a direct publisher destination until written permission permits app-side RSS aggregation; its published RSS terms prohibit third-party aggregation/display.
- Daily current affairs with publication date, publisher, source URL, summary and linked syllabus topics.
- Notes, bookmarks, flashcards, spaced repetition, wrong-answer notebook and revision planner.
- Search across questions, notes, papers and explanations.

## Explain-this-to-me video studio

The video studio converts an aspirant's stated confusion into a short, memorable lesson.

### Learner flow
1. Select a subject/topic or enter a question, concept, current-affairs story or personal description of what is unclear.
2. Choose language, explanation level, duration and visual style. Defaults are beginner-friendly, concise and vertical.
3. Generate a source-grounded lesson plan, script, storyboard, narration, captions and visual prompts.
4. Preview/edit the script and storyboard before rendering.
5. Render a vertical short lesson; offer a longer explainer when a concept needs more time.
6. Complete 3–10 recall questions or a mini quiz. Feed results into topic mastery and revision.

### Formats and styles
- Vertical short video: default 45–90 seconds, configurable 30–180 seconds.
- Detailed explainer: 3–8 minutes.
- Anime/cartoon, 2D motion graphics, whiteboard, infographic, map animation, timeline, cinematic and classroom styles.
- Simple analogies, relatable examples, step-by-step explanations, comparisons, mnemonics, recap and exam takeaways.
- Narration, readable captions, transcript, text summary and adjustable playback speed.
- English, Hindi and extensible Indian-language support.

### UPSC lesson structure
- What is the concept and why does it matter?
- Background and how it works.
- Simple example or analogy.
- Syllabus and paper mapping.
- Prelims facts and common traps.
- Mains dimensions, arguments and examples.
- Recap and knowledge check.

### Grounding, quality and privacy
- Ground static concepts in approved app learning material and cited references.
- For current affairs, show publication date, publisher and original source links; distinguish facts, reported claims, analysis and opinion.
- Never invent laws, constitutional provisions, statistics, judgments, quotations or answer keys. Flag uncertain/changing facts for verification.
- Show source references in video details/transcripts; do not reproduce copyrighted articles or textbook passages verbatim.
- Clearly label AI-generated content as a learning aid, not official UPSC material. Provide feedback and report controls.
- Avoid misleading simplification of maps, borders, conflicts, science and legal topics.
- Keep user doubts private and allow deletion.

### Generation architecture
- Modular asynchronous pipeline: draft → source check → script → storyboard → narration/captions → render → quality check → personal library.
- Provider-neutral adapters for feasible local generation and optional cloud providers; do not hard-code a paid vendor.
- Before cloud rendering, disclose data sharing, estimated time and any cost, and obtain explicit consent. No promise of unlimited free video generation.
- Provide text/diagram/slide fallback when video generation is unavailable.
- Support progress, cancellation, retry, failure reason and resumable status without blocking other app workflows.
- Store lesson metadata, style/language, source references, script, duration, file location, provider/model and version. Cache locally where storage allows.
- Link each video to its topic, transcript, follow-up quiz and revision record.

### Video studio acceptance criteria
- A learner can submit a doubt and receive a simple structured script before rendering.
- Lessons contain syllabus mapping, supported factual claims, recap and knowledge check.
- Style, language, duration and accessibility settings work.
- Failed jobs never appear as completed; progress, cancellation and retry are visible.
- Completed lessons can be replayed and linked to topic mastery.
- Cloud processing and costs are disclosed before submission.

## Initial syllabus taxonomy

- History and Culture: Ancient, Medieval, Modern, Freedom Struggle, post-independence, art and culture.
- Indian Society: diversity, women, population, poverty, urbanisation, social empowerment.
- Geography: physical, Indian, world, resources, agriculture, mapping and disasters.
- Polity and Constitution: constitutional framework, rights, duties, DPSP, Parliament, executive, judiciary, federalism, local government, constitutional/statutory bodies.
- Governance and Social Justice: policies, welfare, health, education, transparency, accountability, e-governance.
- International Relations and Geopolitics: neighbourhood, major powers, groupings, global institutions, treaties and current issues.
- Economy: macroeconomics, banking, monetary/fiscal policy, budget, taxation, external sector, infrastructure, inclusive growth and agriculture.
- Environment: ecology, biodiversity, protected areas, climate, pollution, conventions and environmental governance.
- Science and Technology: space, defence, IT/AI, biotechnology, health, energy and emerging technologies.
- Internal Security and Disaster Management: cyber, border, organised crime, extremism, disaster risk and resilience.
- Ethics: values, attitude, aptitude, emotional intelligence, probity and case studies.
- CSAT: comprehension, reasoning, analytical ability, decision-making, numeracy and data interpretation.
- Essay and Optional: configurable syllabus modules.

## Question and content data model

Each question must store:
- stable ID, language, stem, options, correct answer(s), explanation and difficulty;
- subject, topic, subtopic, syllabus node and tags;
- format (single choice, statement set, match, chronology, map, assertion-reason, comprehension, case);
- source class (authentic PYQ, curated, current affairs, AI draft, note-derived);
- exam, year, paper, question number and official answer-key reference when applicable;
- source title, publisher, canonical URL, publication/access date and licence/redistribution status;
- review status, reviewer, review timestamp, evidence notes and content version.

Near-duplicate detection should combine normalised text, token similarity and semantic similarity. Similarity is a review signal, not an automatic proof of duplication.

## Data ingestion and copyright policy

- Prefer official UPSC question-paper PDFs and official final answer keys as provenance.
- Import or bundle only material that is legally redistributable. A public URL does not itself grant republication rights.
- Where redistribution is not permitted, provide an in-app reader for user-downloaded/legally supplied documents or create original syllabus-aligned practice questions; do not silently copy a third-party question bank.
- Preserve exact paper metadata and distinguish official answer keys from editorial explanations.
- Parse PDFs into structured records; retain page/question references and validate extracted text. Scanned documents require OCR and human verification.
- Content packs are versioned and checksum-verified. Update manifests declare subject, topic, year, paper, record count and licence.

## Architecture

- Presentation: Flutter feature modules and shared design system.
- Domain: question, exam blueprint, answer sheet, scoring policy, syllabus node, content provenance, Mains response and analytics models.
- Data: SQLite local-first repository; schema migrations; indexed question/attempt tables; content-pack manifest and import transactions.
- Services: randomised paper builder, exam timer/state machine, scoring engine, analytics/weak-area engine, spaced-repetition scheduler, PDF/OCR ingestion, source adapters and optional AI drafting.
- Sync: optional authenticated content-pack updates; local data remains usable offline.
- AI: optional user-configured local Ollama or approved compatible endpoint. AI is an assistant for draft generation and feedback, never the authority for PYQ authenticity or answer-key truth.
- Observability: structured, privacy-conscious error logging and CI build/test reports.

## Randomisation and exam integrity

- Build papers from a declared blueprint, not just a flat random pool.
- Enforce topic/subject/difficulty distribution where the pool permits.
- Avoid duplicates within an attempt and prioritise unseen questions across practice sessions.
- Shuffle answer options while preserving the correct-answer mapping.
- Store the exact attempt snapshot so later content updates cannot alter old scores.
- When the validated pool is smaller than the blueprint, show a clear shortage and do not fabricate or repeat questions to fill the paper.

## Skills, study planning and readiness analytics

Preparation completion and examination readiness are separate measures and must never be conflated.
- Preparation completion measures syllabus coverage, learning activities, practice and revision.
- Examination readiness estimates demonstrated performance under relevant test conditions using sufficient recent evidence. It is not a prediction of selection or official UPSC marks.
- Show readiness independently for Prelims GS I, CSAT, Mains GS I–IV, Essay, each selected Optional paper and Interview.
- Display evidence window, sample size, last updated date, strengths, gaps and insufficient-data state. Never infer readiness from syllabus ticks alone.
- Track conceptual understanding, analytical/critical thinking, comprehension, reasoning, numeracy, retention, answer structure, evidence use, time management, decision-making and communication.
- Adaptive planning uses available study time, deadlines, topic importance, performance and revision due dates. Learners can override recommendations.
- Study-time and streak metrics are motivational context, not proof of learning.

## Analytics

- Per-attempt: raw and net score, correct, incorrect, unanswered, negative marks, accuracy, duration and completion.
- Per-topic: attempted, correct, incorrect, accuracy, score contribution and trend.
- Weak-area rules should consider sample size; a topic with very few attempts is labelled insufficient data rather than weak.
- Recommend revision from incorrect answers, low-confidence answers, repeated errors and due spaced-repetition cards.
- Mains: track answer frequency, word count, time, rubric dimensions and self-review trend without claiming objective examiner marks.
- Track syllabus completion, assessed mastery, revision state and readiness separately.
- Track video follow-up quiz performance and topic mastery changes; video views alone do not count as mastery.

## Delivery roadmap and gates

### Phase 0 — Architecture and baseline (this increment)
- Record all-exam scope, content provenance policy, syllabus taxonomy, data model, offline architecture and acceptance criteria.
- Inspect existing Flutter/SQLite foundations and preserve existing user data.

### Phase 1 — Question-bank and Prelims engine
- Expand taxonomy and question browsing/search.
- Implement full exam blueprints, option/question shuffling, saved attempt snapshots, proper GS/CSAT scoring and detailed analytics.
- Add validated content packs in controlled, source-attributed batches.
- Gate: no topic claims 50+ until it has at least 50 distinct validated records; no paper claims complete until coverage is verified.

### Phase 2 — PYQ archive
- Import legally redistributable official papers and final keys, year by year.
- In-app paper/question reader, source provenance, answer explanations and paper completeness dashboard.
- Gate: reconcile question counts and answer keys against the official source for each year/paper.

### Phase 3 — Mains and Essay
- GS I–IV, essay workspace, timed writing, word count, saved drafts, rubrics, model answer references and topic analytics.

### Phase 4 — Optional and Interview
- Optional-subject syllabus tracker and extensible question/answer workspace.
- DAF preparation, issue briefs and mock interview journal.

### Phase 5 — Current affairs and intelligent revision
- Initial in-app news reader is implemented for attributed The Hindu RSS headlines/excerpts with automated topic mapping and direct article links.
- Times of India is linked as a required source but is not ingested into the app until written permission is obtained, because its published RSS terms prohibit third-party aggregation/display.
- Next: editorial relevance scoring, daily digest, saved news notes, Prelims/Mains relevance summaries, syllabus mapping review, spaced repetition and adaptive study plan.
- Add skill trainers, study planner, interactive map/reference explorers and readiness analytics.
- Add provider-neutral explainer-video studio with script-first preview, style/language controls, asynchronous rendering, source-grounded lessons and post-video recall quizzes.

### Phase 6 — AI learning and video studio
- Implement doubt capture and AI mentor grounding.
- Implement script/storyboard/narration/caption generation, provider adapters, rendering job lifecycle, personal video library and post-video quizzes.
- Validate factual grounding, copyright, privacy consent, cost disclosure and fallback behaviour.

### Phase 7 — Production release
- Automated unit, repository, scoring, migration, widget and integration tests.
- Flutter analyze, Android release APK/AAB build, artifact verification, install smoke test, privacy/security review and release notes.

## Acceptance criteria
- The app tracks syllabus completion separately from evidence-based exam readiness.
- Learners can describe an unclear concept and receive a simple, exciting explanation script before optional video rendering.
- Anime/cartoon and other styles, vertical short videos and longer explainers are supported.
- Video lessons include captions/transcripts, syllabus mapping, source-aware explanations, recap and follow-up knowledge checks.
- Video jobs are asynchronous, cancellable and retryable; costs and external data sharing are disclosed before cloud generation.

- Every subject/topic count is real and queryable; minimum target is 50 distinct validated questions per topic before marking it complete.
- Full official PYQ coverage is claimed only for years/papers reconciled with official papers and answer keys and permitted for in-app distribution.
- No question sequence or option order is permanently fixed.
- Each attempt can be reviewed exactly as it was taken.
- Scoring matches the selected official paper rules.
- Results identify correct, wrong, unanswered, negative marks, net score and weak areas with sample-size context.
- Prelims, Mains, Essay, Optional and Interview have distinct workflows appropriate to their formats.
- Core downloaded content and learner progress work offline.
- All automated checks pass and the APK artifact is verified before notifying the user of a completed build.

## Confirmed rollout decisions

- **Languages:** English and Hindi are the first supported product languages. User-facing strings, syllabus labels, explanations, narration and search must carry locale-aware content. Content without a reviewed translation falls back visibly to English; do not machine-translate official questions or answer keys without review.
- **Exam audience:** UPSC CSE is the first complete exam track. The domain model and content taxonomy must support State PSC tracks without pretending every state has the same syllabus, paper pattern, language policy or marking scheme. Each State PSC profile must be separately versioned against that state's latest official notification before its tests are enabled.
- **Optional subjects:** support the complete configurable UPSC optional-subject choice catalogue, including literature choices. Catalogue presence is not a claim that study notes, PYQs or model answers are already available. Each subject's content coverage and validated question counts must be shown independently.
- **Offline:** strong offline support is a core requirement. Learners can use downloaded/approved syllabus and question packs, saved notes, bookmarks, revision cards, attempts and local analytics without a network. Sync, news refresh, cloud AI and video rendering are online-dependent and must show clear offline states. Downloads need version, source, size, licence, checksum and update status metadata.

## Offline-first content and sync contract

1. A local repository is the source of truth for learner-created notes, bookmarks, attempts, answer drafts and revision state.
2. Downloadable content packs are versioned and verified before activation. A partial or corrupt download must not replace the last valid pack.
3. Every record that may sync has a stable ID, schema version, updated timestamp and deletion marker where appropriate.
4. Sync is explicit and retryable. Resolve conflicts deterministically and never silently overwrite a newer answer draft or user note.
5. The app must remain navigable and useful when a request times out, the device is offline or a content provider is unavailable.
6. Clearly distinguish cached content from current content, and display the last successful refresh time.
7. Do not store credentials or API secrets in local content packs. Protect sensitive local data using platform-secure storage and encrypted database/files where required by the threat model.

## State PSC expansion contract

State PSC support is a family of independent exam profiles, not a single generic state exam. Each profile must define its state, commission, notification year/version, language options, stages, paper blueprint, marks, duration, negative marking, qualifying rules, syllabus, official source URLs and last verification date. Until those fields are sourced from the relevant commission's current official notification, show the profile as a configurable preview and do not generate a purported official mock test.

## Bilingual content quality

- Keep stable language-neutral IDs for subjects, topics, questions and learning objectives.
- Store English and Hindi labels as separate reviewed fields, not as translated IDs.
- Preserve official legal and constitutional terminology and provide the original term alongside a plain-language explanation where helpful.
- Search should support both language labels and stable identifiers.
- Track translation review status and source provenance per content item.
- Never imply that a question is an official Hindi/English translation unless it is sourced from the official paper.

## Appearance preferences

- Provide System, Light and Dark modes with immediate preview and persistent local preference.
- Offer selectable, accessible accent palettes while preserving readable contrast and the UPSC Quiz Master brand.
- Apply semantic theme tokens across screens; avoid hard-coded foreground/background colours in feature widgets.
- Keep appearance preferences local and available offline.
- Test theme restoration, switching, text contrast and component states in both brightness modes.
