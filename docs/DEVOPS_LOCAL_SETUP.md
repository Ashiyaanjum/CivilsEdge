# GitLab.com Free + local Jenkins on WSL2

This setup keeps GitHub as the canonical source repository, mirrors commits to GitLab.com Free, runs GitLab CI on the mirrored repository, and runs a second pipeline on a Jenkins controller hosted inside Ubuntu on WSL2. No paid subscription or payment integration is required for this development setup.

## Topology

```text
Developer -> GitHub (canonical main)
                 | push + tags
                 v
          GitLab.com Free mirror
                 |
                 +--> GitLab CI (hosted runner when available / quota permits)
                 |
                 +--> GitLab webhook
                           |
                           v
                 Jenkins in Ubuntu WSL2
                           |
                           +--> Flutter analyze + tests
                           +--> Android debug/release build
                           +--> Gitleaks + Trivy
                           +--> checksums + archived artifacts
```

Do not push directly to the GitLab mirror. GitHub remains the single source of truth. GitLab CI hosted runner availability and compute quotas are controlled by GitLab and can change; this configuration does not guarantee unlimited free compute. For zero hosted-runner usage, disable GitLab hosted jobs and use the local Jenkins agent.

## 1. Create the GitLab.com Free project

1. Sign in at https://gitlab.com.
2. Create a **blank project** named `UPSC-Quizz-App1` under your personal namespace.
3. Keep the repository empty (do not initialise it with a README).
4. Set visibility to Private unless you explicitly choose otherwise.
5. Copy the project clone URL, for example `https://gitlab.com/Ashiyaanjum/UPSC-Quizz-App1.git`.

The connected GitLab account currently authenticates as `Ashiyaanjum`, but the project does not yet exist. Project creation and token configuration still require your GitLab UI action.

## 2. Create a GitLab mirror token

Create a GitLab personal/project access token restricted to this project with repository write access (write_repository). Set an expiry and store it only as a GitHub Actions secret. Never paste it into chat, commit it, or put it in a URL.

In GitHub, open **Settings → Secrets and variables → Actions → New repository secret**:

- Name: `GITLAB_MIRROR_TOKEN`
- Value: the GitLab token.

The mirror workflow uses `GITLAB_PROJECT_PATH` as a repository variable. Set it to `Ashiyaanjum/UPSC-Quizz-App1` under **Settings → Secrets and variables → Actions → Variables**. If you choose a different project path, use that exact URL-encoded namespace/project path.

After the project and secret exist, push the setup branch and merge it to GitHub `main`. The mirror workflow then sends commits and tags to GitLab.

## 3. Install Jenkins in Ubuntu on WSL2

Open the Ubuntu WSL terminal. Ensure systemd is enabled. In `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

If changed, run `wsl.exe --shutdown` from Windows PowerShell, then reopen Ubuntu.

Run the repository installer:

```bash
bash devops/wsl/install-jenkins.sh
```

The script installs the Jenkins LTS controller using the official Debian package repository and Java 21, enables the service, and prints the initial unlock password location. Open http://localhost:8080 from Windows. Complete the setup wizard and install the suggested plugins plus:
- Git
- Pipeline
- GitLab
- Credentials Binding
- Workspace Cleanup

Keep Jenkins bound to localhost unless remote access is deliberately secured. Do not expose port 8080 publicly.

## 4. Prepare the WSL build toolchain

Jenkins controller Java and Android build Java are separate concerns. Jenkins LTS currently requires a supported Java runtime; the app build should use a compatible JDK (the existing GitHub pipeline uses JDK 17).

Install and verify:
- Git
- Flutter stable and its matching Dart SDK
- Android command-line tools, platform SDK 36 and build tools
- JDK 17 for Flutter/Gradle builds
- Gitleaks
- Trivy

Run:

```bash
bash devops/wsl/preflight.sh
```

The preflight script reports missing tools; it does not install Android SDK components or accept licences automatically. Complete Android SDK setup and `flutter doctor --android-licenses` as prompted by the official Flutter/Android documentation. Ensure the Jenkins service account can access the Flutter and Android SDK paths. If Jenkins runs as the `jenkins` user, configure those paths in the Jenkins node environment and grant only the minimum required group permissions.

## 5. Create the Jenkins pipeline job

1. In Jenkins, create **New Item → Pipeline** named `upsc-quiz-master`.
2. Choose **Pipeline script from SCM**.
3. SCM: Git.
4. Repository URL: `https://github.com/Ashiyaanjum/UPSC-Quizz-App1.git`.
5. Branch: `*/main`.
6. Script path: `Jenkinsfile`.
7. Add a GitHub webhook or configure the GitLab plugin webhook after the GitLab mirror is active. A GitLab webhook can call Jenkins' GitLab plugin endpoint; configure a shared secret/token in Jenkins and GitLab, and never commit it.
8. Save and run **Build Now** once manually.

The Jenkins agent must have Flutter, Dart, JDK 17, Android SDK, Gitleaks, Trivy and enough free disk space. The existing Jenkinsfile uses shell steps and archives the Android APK plus SHA-256 checksum.

## 6. Configure GitLab CI

The repository contains `.gitlab-ci.yml`. GitLab.com provides hosted runners when enabled for the namespace/project, but usage can be quota-limited. Open **Project → Settings → CI/CD → Runners** and verify a runner is available. The first pipeline should run on a push from the GitHub mirror workflow.

Do not add signing keys or provider API keys to GitLab variables for now. Android signing and publishing remain disabled until explicitly approved.

## 7. Acceptance checks

- [ ] GitLab project exists and is private.
- [ ] GitHub Actions secret `GITLAB_MIRROR_TOKEN` and variable `GITLAB_PROJECT_PATH` are configured.
- [ ] A commit pushed to GitHub appears in GitLab without manual copy.
- [ ] GitLab CI pipeline runs and its format, analyze, tests, security and build jobs finish successfully.
- [ ] Jenkins is reachable at localhost:8080 from Windows.
- [ ] Jenkins Pipeline checks out the canonical GitHub repository.
- [ ] Jenkins format, analyze, tests, Gitleaks and Trivy stages pass.
- [ ] Jenkins Android artifact and checksum are archived.
- [ ] No signing secret, token, or API key appears in source or logs.

## Desktop build limitation

WSL2 Linux can build the Linux Flutter target once Linux desktop dependencies are installed. It cannot produce native Windows or macOS release binaries. Windows builds must run on a Windows host/runner and macOS builds on a macOS host/runner. Those platform builds will be added as separate CI jobs and must be installation-tested on their native operating systems.

## Official references

- Jenkins Linux installation: https://www.jenkins.io/doc/book/installing/linux/
- Jenkins Debian packages: https://pkg.jenkins.io/debian/
- GitLab create project: https://docs.gitlab.com/user/project/
- GitLab CI quick start: https://docs.gitlab.com/ci/quick_start/
- GitLab hosted runners: https://docs.gitlab.com/ci/runners/hosted_runners/
- GitLab repository mirroring: https://docs.gitlab.com/user/project/repository/mirror/
