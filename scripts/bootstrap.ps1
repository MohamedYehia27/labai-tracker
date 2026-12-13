# One-time setup on Windows (PowerShell), run from the repository root:
#   powershell -ExecutionPolicy Bypass -File scripts/bootstrap.ps1
# Needs: Flutter SDK, Node.js (for the Firebase CLI), and a Firebase project.
$ErrorActionPreference = "Stop"

Write-Host "1/5 Generating Android and iOS project folders..."
flutter create . --project-name labai_tracker --org il.ac.kinneret --platforms android,ios

Write-Host "2/5 Adding Firebase and the QR scanner packages..."
flutter pub add firebase_core firebase_auth cloud_firestore mobile_scanner

Write-Host "3/5 Setting Android minSdk to 23 (required by Firebase)..."
$gradleKts = "android/app/build.gradle.kts"
$gradle = "android/app/build.gradle"
if (Test-Path $gradleKts) {
  (Get-Content $gradleKts) -replace 'minSdk = flutter\.minSdkVersion', 'minSdk = 23' | Set-Content $gradleKts
} elseif (Test-Path $gradle) {
  (Get-Content $gradle) -replace 'minSdkVersion flutter\.minSdkVersion', 'minSdkVersion 23' | Set-Content $gradle
}

$projectId = Read-Host "Firebase project ID (from the Firebase console)"

Write-Host "4/5 Connecting the app to your Firebase project..."
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=$projectId --platforms=android,ios

Write-Host "5/5 Publishing the Firestore security rules..."
firebase deploy --only firestore:rules --project $projectId

Write-Host "Done. Run: flutter analyze ; flutter test ; flutter run"
