# DevOps and security delivery

## Pipeline layout

The repository provides three CI entry points:

- GitHub Actions: Android CI, unsigned release APK build, and signed release/App Bundle workflow.
- GitLab CI: format, analysis, tests, Gitleaks secret scanning, Trivy filesystem scanning, and release APK artifact.
- Jenkins: declarative pipeline for toolchain validation, dependency resolution, formatting, static analysis, tests, Gitleaks, Trivy, release APK, checksums, and artifact fingerprinting.

GitLab and Jenkins definitions are integration-ready configuration. They only execute after the repository is connected to a GitLab project or Jenkins controller with a correctly provisioned agent. Do not claim those external systems are active until a real run is visible.

## Required Jenkins agent

Provision a Linux agent with Flutter stable and matching Dart SDK, JDK 17, Android SDK command-line tools and accepted licenses, Git, Python 3, Gitleaks, Trivy, and enough disk space for Gradle and Android build caches.

Create a Pipeline job from SCM and point it at the repository Jenkinsfile. Keep agent tools updated and pin versions in the Jenkins agent image in a controlled environment.

## GitLab setup

Import or mirror this repository into GitLab and enable CI/CD pipelines. The root .gitlab-ci.yml is the pipeline entry point. Configure protected branches/tags and restrict who can edit CI configuration. Review scanner image versions and pin them to approved immutable digests for production.

## Signing and publishing

Never commit keystores, signing properties, service-account JSON, API tokens, or passwords.

The GitHub release workflow expects protected repository secrets:

- ANDROID_KEYSTORE_BASE64
- ANDROID_KEYSTORE_PASSWORD
- ANDROID_KEY_ALIAS
- ANDROID_KEY_PASSWORD
- PLAY_SERVICE_ACCOUNT_JSON (only if Google Play publishing is explicitly enabled)

Use equivalent masked, protected GitLab CI variables and Jenkins Credentials bindings if those systems are used for signed releases. Keep signing credentials unavailable to untrusted fork merge requests. Use a dedicated upload key, not a personal keystore, and retain a secure offline backup.

The current GitHub Actions APK workflow creates an unsigned release APK for internal testing. The signed release workflow is separate and requires signing secrets. Play publishing remains an explicit manual action; no pipeline should publish to production automatically.

## Security controls

- Least-privilege CI permissions and protected release environments.
- Secret scanning with Gitleaks and dependency/configuration scanning with Trivy.
- Dependency review and regular Flutter/Dart/Android toolchain updates.
- No credentials in source, logs, test fixtures, screenshots, or generated artifacts.
- HTTPS for network traffic, strict URL validation, and safe external-link handling.
- Local-first storage for private notes and learning progress; do not log user-entered doubts or personal data.
- Explicit consent and disclosure before sending doubt text or learning history to a cloud AI/video provider.
- Validate and sanitize imported files; enforce file size/type limits.
- Keep source attribution and licensing for question banks, news, images, voices, and generated videos.
- Add backend authentication, authorization, rate limiting, audit logging, encrypted transport, and server-side secrets only if/when a backend is introduced. Never embed provider API keys in the mobile app.

## Release gate

A release candidate is not complete until formatting, static analysis, unit/widget tests, and security scans pass; release APK and Android App Bundle build; APK/AAB are install-tested on supported Android versions; app data persistence, migrations, offline states, deep links, accessibility, and error handling are tested; privacy policy and data-safety declarations match actual app behavior; all visible content is accurate, licensed, attributed, and reviewed; and exact artifact hashes are recorded.

The project must not claim complete UPSC syllabus coverage or a feature as live until its content, behavior, and tests meet documented acceptance criteria.
