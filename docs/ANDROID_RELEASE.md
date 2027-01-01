# Android production release and Play Store checklist

This repository uses GitHub Actions for continuous integration and signed Android releases.

## Pipelines

- **Android CI** runs on pushes to `main`, pull requests targeting `main`, and manual dispatch. It checks formatting, runs Flutter analysis and tests, builds a debug APK and stores it as a short-lived artifact.
- **Android Release** runs for version tags such as `v1.2.0` or by manual dispatch. It requires a release keystore, runs checks and tests, builds a signed APK and Android App Bundle, verifies the outputs and publishes version-tagged GitHub Releases.
- Google Play upload is a separate, explicitly selected step in a manual release run. It uploads the App Bundle to the selected track with draft status; it does not automatically roll out to production.

## Required GitHub Actions secrets

Create these under **Repository → Settings → Secrets and variables → Actions**. Never commit any of these values or the keystore.

| Secret | Purpose |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded upload keystore file |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Upload key alias |
| `ANDROID_KEY_PASSWORD` | Upload key password |
| `PLAY_SERVICE_ACCOUNT_JSON` | Google Play Developer API service-account JSON, only needed for Play upload |

Create and securely back up the upload key. For example, on a trusted machine:

```bash
keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upsc-quiz-master
base64 -w 0 upload-keystore.jks
```

Store the generated base64 string and passwords as GitHub Actions secrets. Keep an encrypted offline backup of the keystore and credentials. If the upload key is lost, follow Google's upload-key reset process; do not generate a new key for every release.

## GitLab release signing

The GitLab `android_release_apk` job uses the same four signing values as GitHub Actions. Add them under **Project → Settings → CI/CD → Variables** as masked and protected variables:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Generate the base64 value on the trusted machine holding the keystore:

```bash
base64 -w 0 ~/upload-keystore/civilsedge-upload.jks
```

Copy the one-line output directly into the `ANDROID_KEYSTORE_BASE64` variable. Do not put the keystore or the encoded value in the repository. Protect the branch/tag that is allowed to create release artifacts. The GitLab release job intentionally fails if the four variables are missing rather than silently producing a debug-signed distribution artifact.

The local Android build and both CI providers must use the exact same keystore, alias, and passwords. Do not regenerate the key after distributing builds.

## Google Play setup

1. Create the app in Play Console and confirm the final application ID before the first upload. This workflow currently expects `com.upscquizmaster.upsc_quiz_master`. Package IDs cannot be changed after publication.
2. Complete developer identity and account verification in Play Console.
3. Configure Play App Signing and register the upload key.
4. Enable the Google Play Android Developer API in the Google Cloud project.
5. Create a service account, grant it access to the app in Play Console, and store its JSON credentials in `PLAY_SERVICE_ACCOUNT_JSON`.
6. Run **Android Release** manually, choose a track, and explicitly set `publish_to_play` to true. The pipeline uploads as a draft for review before rollout.

## Versioning and updates

- Update `version: x.y.z+N` in `pubspec.yaml` for each release. The value before `+` is the user-visible version; the integer after `+` is Android's monotonically increasing version code.
- Commit and merge the tested change to `main`.
- Create and push a new version tag, for example `git tag v1.2.0 && git push origin v1.2.0`.
- The release workflow produces the signed APK and AAB and attaches them to a GitHub Release.
- For Play distribution, run the manual workflow and choose the intended track. Review the draft in Play Console before production rollout.

## Store readiness checklist

- [ ] Confirm the final application ID and app name.
- [ ] Generate original launcher icon, feature graphic, phone screenshots and store listing copy.
- [ ] Host `PRIVACY_POLICY.md` as a public, non-editable HTTPS web page and add its URL to the app and Play Console.
- [ ] Complete the Play Console Data safety form based on the final SDKs and network behaviour.
- [ ] Complete content rating, target audience, ads declaration, app access and other App content declarations.
- [ ] Verify all third-party question-bank content licences and attribution/redistribution permissions.
- [ ] Confirm target API compliance at submission time; this workflow currently sets compile and target SDK to API 36.
- [ ] Test signed APK and AAB on supported physical devices, including fresh install, upgrade install, offline mode, file upload/open/delete, network failure and accessibility.
- [ ] Review crash-free operation, privacy disclosures, accessibility, performance and Play policy compliance.
- [ ] Complete any Play Console testing requirements applicable to the developer account before production access.

## Current release limitations

A passing CI pipeline is not by itself proof that an app is production-ready or approved by Google Play. The current app still has a limited 20-question starter set, a third-party public question API whose completeness and licensing need validation, local progress totals, and a local notes feature without OCR or document extraction. These product gaps must be addressed and tested before representing the app as a complete UPSC preparation product.

The release workflow does not publish to production automatically. Play upload is opt-in and draft-only so a human can review each release.
