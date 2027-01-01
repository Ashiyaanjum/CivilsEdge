#!/usr/bin/env bash
set -u

check() {
  local name="$1"
  local command_name="$2"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf 'OK      %-20s %s\n' "$name" "$(command -v "$command_name")"
  else
    printf 'MISSING %-20s %s\n' "$name" "$command_name"
  fi
}

echo "=== UPSC Quiz Master WSL DevOps preflight ==="
check "git" git
check "java" java
check "flutter" flutter
check "dart" dart
check "adb" adb
check "gitleaks" gitleaks
check "trivy" trivy
check "docker" docker

if command -v java >/dev/null 2>&1; then java -version 2>&1 | head -n 2; fi
if command -v flutter >/dev/null 2>&1; then flutter --version; flutter doctor -v; fi
if command -v adb >/dev/null 2>&1; then adb version; fi
if command -v docker >/dev/null 2>&1; then docker version --format 'Docker server: {{.Server.Version}}' 2>/dev/null || echo "Docker CLI found; Docker daemon is not reachable."; fi

echo
echo "Android SDK environment:"
printf 'ANDROID_HOME=%s\n' "${ANDROID_HOME:-<unset>}"
printf 'ANDROID_SDK_ROOT=%s\n' "${ANDROID_SDK_ROOT:-<unset>}"
if command -v sdkmanager >/dev/null 2>&1; then sdkmanager --list_installed 2>/dev/null | head -n 30; else echo "sdkmanager not found"; fi

echo
echo "Jenkins:"
if command -v systemctl >/dev/null 2>&1; then
  systemctl is-active jenkins 2>/dev/null || true
else
  echo "systemd is unavailable in this WSL session."
fi
