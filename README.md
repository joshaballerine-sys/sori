# InvestAi — Build & Release via GitHub Actions

This repo will build a **release APK** and automatically publish a **GitHub Release** with the APK attached.
No local Flutter installation required.

## How to use
1. Create a new GitHub repository and upload this project (branch `main`).
2. Go to **Actions** and run the workflow **Build & Release Android APK** (or just push to `main`).
3. After it finishes, open **Releases** of the repo and download `app-release.apk`.

Notes:
- Workflow uses Flutter **3.32.8** and auto-creates the `android/` folder via `flutter create` to avoid Gradle issues.
- App is a minimal placeholder (daily 3% display and referral % progression). You can replace `lib/main.dart` later.
- Support email is `nimafarzadi21@gmail.com` inside the app (Snackbar).
