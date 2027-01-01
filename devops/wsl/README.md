# WSL2 DevOps scripts

- `install-jenkins.sh`: installs the official Jenkins LTS Debian package and Java 21 controller runtime on Ubuntu WSL2 with systemd.
- `preflight.sh`: reports the local Flutter/Android/Java/Git/security/Docker toolchain and Jenkins service state.

Run from the repository root:

```bash
bash devops/wsl/install-jenkins.sh
bash devops/wsl/preflight.sh
```

Review `docs/DEVOPS_LOCAL_SETUP.md` before exposing Jenkins or configuring tokens. Never store credentials in these scripts.
