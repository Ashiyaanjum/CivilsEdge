pipeline {
    agent any
    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
        timeout(time: 45, unit: 'MINUTES')
    }
    environment {
        FLUTTER_SUPPRESS_ANALYTICS = 'true'
        PUB_CACHE = "${WORKSPACE}/.pub-cache"
    }
    stages {
        stage('Toolchain') {
            steps {
                sh 'command -v flutter && command -v dart && flutter --version && java -version'
            }
        }
        stage('Dependencies') {
            steps { sh 'flutter pub get' }
        }
        stage('Format and Analyze') {
            parallel {
                stage('Format check') {
                    steps { sh 'dart format --output=none --set-exit-if-changed lib test' }
                }
                stage('Static analysis') {
                    steps { sh 'flutter analyze --no-fatal-infos' }
                }
            }
        }
        stage('Tests') {
            steps { sh 'flutter test --reporter expanded' }
        }
        stage('Secrets and filesystem security') {
            steps {
                sh '''
                    set -eu
                    command -v gitleaks >/dev/null 2>&1 || { echo "gitleaks is required on the Jenkins agent"; exit 1; }
                    command -v trivy >/dev/null 2>&1 || { echo "Trivy is required on the Jenkins agent"; exit 1; }
                    gitleaks detect --source . --redact --exit-code 1
                    trivy fs --scanners vuln,misconfig,secret --severity HIGH,CRITICAL --exit-code 1 --ignore-unfixed .
                '''
            }
        }
        stage('Build release APK') {
            steps {
                sh '''
                    set -eu
                    dart run flutter_launcher_icons
                    flutter build apk --release
                    test -s build/app/outputs/flutter-apk/app-release.apk
                    sha256sum build/app/outputs/flutter-apk/app-release.apk > build/app/outputs/flutter-apk/app-release.apk.sha256
                '''
            }
        }
        stage('Archive build') {
            steps {
                archiveArtifacts artifacts: 'build/app/outputs/flutter-apk/app-release.apk,build/app/outputs/flutter-apk/app-release.apk.sha256', fingerprint: true
            }
        }
    }
    post {
        always { cleanWs(deleteDirs: true, notFailBuild: true) }
    }
}
