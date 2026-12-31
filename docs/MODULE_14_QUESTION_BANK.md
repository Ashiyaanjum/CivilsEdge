# Module 14 — Dynamic AI-Powered UPSC Question Bank

## Implemented foundation

- Versioned SQLite schema for questions, topics, question attempts, bookmarks and generation jobs.
- Typed question provenance: uploaded notes, AI-generated, internet research, authentic PYQ and curated practice.
- Per-question subject, topic, subtopic, difficulty, format, source title/reference, PYQ year/paper, source date and review state.
- Deterministic structural validation and prompt-similarity duplicate detection.
- Human editorial review queue. Only validated questions enter quizzes.
- Randomised question selection, safe option shuffling, unseen-first selection, incorrect-question revision, bookmarking and persisted attempt history.
- Practice mode with immediate explanations and timed mock-test mode.
- Question-bank dashboard counts and real validated topic availability.
- Public online question records can be imported when they contain question, options, answer and explanation; imported rows remain pending review.
- User-selected HTTPS report/article pages can be used as evidence for original question drafts.
- Selectable text from PDF, DOCX, PPTX, TXT, MD and CSV notes can be extracted and used as evidence for AI question drafts. Image-only scans still need OCR.

## AI provider configuration

The app uses an OpenAI-compatible chat-completions endpoint. Ollama can serve this API locally without a paid AI subscription.

Android emulator default:
- Base URL: `http://10.0.2.2:11434/v1`
- Model: `qwen2.5:7b`

For a physical Android phone, the emulator alias does not work. Build with a LAN-reachable Ollama host URL, for example:

```bash
flutter build apk --release   --dart-define=QUESTION_AI_BASE_URL=http://192.168.1.20:11434/v1   --dart-define=QUESTION_AI_MODEL=qwen2.5:7b
```

Replace the example host with the actual reachable address of the machine running Ollama. Configure Ollama networking and the host firewall deliberately; do not expose an unauthenticated model endpoint to the public internet. For hosted OpenAI-compatible services, provide `QUESTION_AI_API_KEY` through a secure build secret, not source control.

## Safety and editorial rules

- AI output is stored as a draft and is not automatically activated.
- Publicly imported questions remain pending review.
- Authentic PYQ classification requires explicit source metadata, year, paper and original reference. Otherwise, a record is classified as internet research.
- Structural validation checks fields and option indexes; it does not prove factual accuracy.
- The review screen is a human editorial gate. The reviewer must check every statement, answer and source.
- Duplicate detection is a conservative text-similarity heuristic, not semantic plagiarism detection.
- A source with too little extractable text yields no questions rather than fabricated output.
- Copyrighted question banks must not be copied. Generate original questions from permitted evidence and cite the evidence source.

## Current limitations / acceptance gaps

This is a first implementation increment, not full completion of the Module 14 acceptance criteria:

1. The bundled validated question pool is still only the 20 original curated starter questions. Existing topics therefore do not yet meet the 50-question target.
2. AI generation requires a reachable configured Ollama/OpenAI-compatible endpoint. The app does not bundle a language model.
3. Note-to-question extraction supports selectable text in PDF, DOCX, PPTX, TXT, MD and CSV. Scanned PDF/image OCR and handwriting recognition are not yet implemented.
4. The public question API is a third-party source. Its completeness, licensing, answer-key accuracy and official PYQ status are not guaranteed.
5. Public-source research currently accepts a user-supplied HTTPS HTML page. Automated source discovery, RSS ingestion and background current-affairs monitoring are not yet implemented.
6. The review gate is manual; automated independent fact-checking, statement-by-statement evidence checks and semantic duplicate detection are not yet available.
7. Question generation is initiated by the learner; automatic background batch scheduling after every upload or newly discovered report is not yet enabled.
8. Topic selection is currently subject-filtered; full chapter/subtopic taxonomy and custom per-topic quiz selection need expansion.

The UI displays actual validated counts. It must not imply that a topic has 50 questions when it does not.
