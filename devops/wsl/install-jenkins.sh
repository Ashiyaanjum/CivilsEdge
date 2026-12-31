#!/usr/bin/env bash
set -Eeuo pipefail

if ! grep -qE '^ID=ubuntu$' /etc/os-release; then
  echo "This installer is intended for Ubuntu under WSL2." >&2
  exit 1
fi

if ! command -v systemctl >/dev/null 2>&1; then
  echo "systemctl is unavailable. Enable systemd in /etc/wsl.conf, run 'wsl.exe --shutdown' from PowerShell, and reopen Ubuntu." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y ca-certificates curl fontconfig openjdk-21-jre

sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://pkg.jenkins.io/debian/jenkins.io-2026.key -o /etc/apt/keyrings/jenkins-keyring.asc
sudo chmod 0644 /etc/apt/keyrings/jenkins-keyring.asc
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian binary/" |
  sudo tee /etc/apt/sources.list.d/jenkins.list >/dev/null

sudo apt-get update
sudo apt-get install -y jenkins
sudo systemctl enable jenkins
sudo systemctl restart jenkins

echo
echo "Jenkins service status:"
sudo systemctl --no-pager --full status jenkins || true
echo
echo "Open Jenkins from Windows: http://localhost:8080"
echo "Initial unlock password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
echo
echo "Next: complete the setup wizard and install Git, Pipeline, GitLab, Credentials Binding and Workspace Cleanup plugins."
