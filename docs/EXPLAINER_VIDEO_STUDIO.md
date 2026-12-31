# Explain-this-to-me Video Studio

## Product goal

Let an aspirant explain in their own words what they do not understand. Convert that doubt into a clear, exciting, beginner-friendly visual lesson, preferably a vertical short video that feels as engaging as a reel without sacrificing factual accuracy.

This is a planned feature. It must not be represented as shipped until the end-to-end generation, playback, quiz, privacy and failure paths are implemented and tested.

## Learner experience

1. The learner opens **Explain a doubt** from a subject/topic, question review, current-affairs item, notes page or the AI mentor.
2. They type or dictate the doubt in natural language, or paste a question / select a syllabus topic.
3. The app asks one short clarifying question only when the doubt is too ambiguous to explain correctly.
4. The learner chooses:
   - explanation level: absolute beginner, school-level, standard UPSC or advanced;
   - language: English, Hindi and supported Indian languages;
   - format: vertical short (default 45–90 seconds), detailed explainer (3–8 minutes), or slide/diagram lesson;
   - visual style: anime, cartoon, 2D character animation, motion graphics, whiteboard, infographic, map animation, timeline, classroom or cinematic;
   - narration voice and playback speed;
   - captions on/off (on by default).
5. The AI creates a source-grounded explanation, then displays the script and storyboard for preview/editing.
6. The learner can regenerate a scene, simplify a paragraph, change the analogy, change the style or proceed to rendering.
7. A render job runs asynchronously. The learner can see progress, cancel, retry and continue using other app features.
8. The finished video is saved to the learner's private library with transcript, sources, summary and linked syllabus topics.
9. A short recall quiz (3–10 questions) checks understanding. Incorrect answers create revision cards and update assessed topic mastery.

## Teaching style

Every lesson should:
- start with a relatable question, curiosity hook or everyday analogy;
- explain one learning objective at a time in plain language;
- introduce technical terms only after explaining them;
- use a concrete example, comparison, visual metaphor or step-by-step sequence;
- connect the concept to the UPSC syllabus and paper;
- identify Prelims facts, likely misconceptions and common traps where relevant;
- provide Mains dimensions, balanced arguments, examples and way-forward points where relevant;
- finish with a concise recap and a knowledge check.

Avoid clickbait, misleading simplifications, unnecessary effects and dense on-screen paragraphs. Keep captions readable on mobile.

## Source and accuracy policy

- Ground static topics in approved app learning content and traceable authoritative references.
- For current affairs, include publisher, publication date, original URL and access date. Distinguish verified facts, reported claims, editorial analysis and opinion.
- Prefer primary sources for laws, constitutional provisions, judgments, schemes, official data, reports and government announcements.
- Never invent article numbers, legal provisions, dates, statistics, judgments, quotations, answer keys or official positions.
- Display source references in the video details and transcript. A generated video is a learning aid, not an official UPSC resource.
- Do not reproduce full newspaper articles, textbook chapters, copyrighted images, character designs or third-party videos without permission. Use short attributed excerpts only where legally allowed; otherwise paraphrase and create original visuals.
- Add a visible AI-generated label and a report-content action.
- If evidence is conflicting or insufficient, state the uncertainty and ask for verification rather than presenting a definitive claim.

## Technical design

Use a provider-neutral pipeline with independently testable services:

- Doubt intake and context resolver
- Syllabus/topic resolver
- Source retrieval and evidence pack builder
- Explanation planner and script generator
- Factual claim checker / citation validator
- Storyboard and scene planner
- Visual asset adapter
- Text-to-speech / narration adapter
- Caption and transcript generator
- Video renderer adapter
- Render job repository and status worker
- Quality and safety checker
- Private video library repository
- Follow-up quiz and mastery updater

Suggested job states:
- draft
- awaiting_user_review
- queued
- preparing_assets
- generating_voice
- rendering
- quality_check
- completed
- failed
- cancelled

Jobs must be idempotent and resumable where the provider supports it. A failed scene must not create a completed video record. Store structured failure codes and safe user-facing explanations.

## Local-first and cloud options

- Offer a lightweight local mode where possible: script, storyboard, diagrams, slides, captions and optionally locally available narration/rendering.
- Allow a user-configured local model / Ollama endpoint for text generation where supported.
- Offer optional cloud rendering adapters only when configured and legally available.
- Do not promise unlimited free AI video generation. Before any cloud job, show provider, what content is sent, expected wait, quota/price estimate where available, and request explicit consent.
- Do not upload personal notes, DAF content or user recordings to a cloud provider without separate consent.
- If video rendering is unavailable, provide a useful script + storyboard + slide/diagram lesson and let the learner retry later.

## Data and privacy

Persist:
- job ID and learner ownership;
- original doubt and optional resolved topic;
- level, language, format, style, voice and duration;
- evidence/source references and retrieval timestamps;
- script, storyboard, captions and transcript;
- provider/model and generation version;
- status, progress, timestamps, failure details;
- local media path or remote asset reference;
- quiz result and topic mastery evidence.

Keep generated media private by default. Provide delete controls for the doubt, script, generated media and associated metadata. Define retention and storage limits. Never log API keys, full private notes or unnecessary personal details.

## Accessibility and usability

- Captions on by default and downloadable transcript.
- High-contrast captions and safe text margins for vertical screens.
- Playback speed control and pause/seek.
- Audio-only and text/diagram alternatives.
- Screen-reader labels for controls.
- Low-bandwidth option and clear media-size estimate.
- Show generation progress without blocking navigation.

## Acceptance tests

- A learner can submit a plain-language doubt from a topic, question or news item.
- The system resolves the syllabus topic or transparently marks it unclassified.
- A script and storyboard are previewable before rendering.
- Beginner-level explanations use simple language and a concrete example.
- Anime/cartoon and at least one non-character style can be selected when the configured provider supports them.
- Captions and transcript are generated and remain accessible.
- Source metadata is visible and factual claims are traceable.
- Cloud data sharing and cost are disclosed and consented to before upload/render.
- Jobs can be cancelled and retried; failed jobs never appear as completed.
- Completed videos can be replayed from the private library.
- Follow-up quiz results update topic mastery; video views alone never count as mastery.
- Tests cover offline, timeout, malformed provider output, missing source, storage failure and cancellation cases.

## Free allowance and paid plans

The initial allowance is **up to 20 successful video generations per learner account per day**. The daily allowance resets at the account's configured quota-reset boundary (use a documented, consistent timezone; default to India Standard Time for the India launch). A generation is counted only after a render completes and passes the minimum quality check; cancelled, failed or provider-rejected jobs do not consume an allowance. Re-rendering an already completed video after a user edit counts as a new generation and must be shown clearly before confirmation.

After the daily 20-generation free allowance is exhausted, additional video renders require an active paid plan or an explicitly approved higher quota. Do not invent prices before a payment provider and India-market pricing are approved. The product must not silently charge, start a trial, or submit a payment. Show plan features, renewal interval, total price and applicable taxes before checkout; require explicit confirmation and provide subscription-management and cancellation paths. Do not invent prices before a payment provider and India-market pricing are approved.

Quota and entitlement enforcement must be server-authoritative once cloud generation and accounts are introduced. The client may display remaining credits but must never be trusted to grant them. Use an atomic reservation/commit/release ledger keyed by account and idempotency key to prevent concurrent requests from bypassing limits. Failed/cancelled jobs release reservations. Keep a clear generation history and receipt trail. Do not use device identifiers as a substitute for account identity or fingerprint users.

For local-only generation, explain that cloud subscription entitlements do not apply and that performance depends on the device. Never send doubt text, notes, voice recordings or learning history to a provider before the learner sees the provider, data categories, retention summary and any charge/quota impact and gives consent.

The free allowance is five successful videos, not five scripts: script and storyboard previews, text explanations, diagrams and quizzes remain available without consuming a video generation. A learner who has exhausted the allowance must still be able to learn using those alternatives.

## Acceptance tests for quota

- A learner sees up to 20 successful video generations available for the current quota day.
- Two simultaneous requests cannot spend the same remaining credit twice.
- Failed, cancelled and rejected jobs do not consume credits.
- Successful completion consumes exactly one credit, including retry/idempotency edge cases.
- A 21st successful render cannot start without an active paid entitlement or an explicitly approved higher quota.
- A user sees the quota impact and any price before starting a paid render.
- Expired, cancelled, refunded and renewed subscriptions are reflected by server-side entitlement checks.
- Offline/local script, storyboard, text and diagram paths remain usable after video credits are exhausted.


## Daily quota clarification

The initial free quota is **20 successful rendered videos per learner account per quota day**, not 20 script previews. Failed, cancelled or provider-rejected jobs release their reservation and do not count. A completed video counts once. Use an atomic, server-authoritative quota ledger when accounts/cloud rendering are introduced; the client must not be able to reset or increase the quota. Display the remaining daily allowance and reset time clearly. Paid plans may offer additional generations, but exact tiers and prices remain undecided until the provider, operating costs and billing rules are selected.
