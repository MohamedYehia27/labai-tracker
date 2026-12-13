#!/usr/bin/env bash
# One-time setup on macOS or Linux, run from the repository root:
#   bash scripts/bootstrap.sh
# Needs: Flutter SDK, Node.js (for the Firebase CLI), and a Firebase project.
set -euo pipefail

echo "1/5 Generating Android and iOS project folders..."
flutter create . --project-name labai_tracker --org il.ac.kinneret --platforms android,ios

echo "2/5 Adding Firebase and the QR scanner packages..."
flutter pub add firebase_core firebase_auth cloud_firestore mobile_scanner

echo "3/5 Setting Android minSdk to 23 (required by Firebase)..."
if [ -f android/app/build.gradle.kts ]; then
  sed -i.bak 's/minSdk = flutter\.minSdkVersion/minSdk = 23/' android/app/build.gradle.kts
  rm -f android/app/build.gradle.kts.bak
elif [ -f android/app/build.gradle ]; then
  sed -i.bak 's/minSdkVersion flutter\.minSdkVersion/minSdkVersion 23/' android/app/build.gradle
  rm -f android/app/build.gradle.bak
fi

read -rp "Firebase project ID (from the Firebase console): " PROJECT_ID

echo "4/5 Connecting the app to your Firebase project..."
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project="$PROJECT_ID" --platforms=android,ios

echo "5/5 Publishing the Firestore security rules..."
firebase deploy --only firestore:rules --project "$PROJECT_ID"

echo "Done. Run: flutter analyze && flutter test && flutter run"
