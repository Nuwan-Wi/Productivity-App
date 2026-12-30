# Productivity Manager

> **Version 2.0.0** · All-in-one personal productivity & finance manager built with **Flutter**.

Productivity Manager brings your **Finances**, **Tasks**, **Groceries**, and **Wishlist** into one clean, offline-first mobile workspace — redesigned in **v2.0.0** with a modern Indigo design system, fluid micro-animations, and smart spending insights.

---

## ✨ What's New in v2.0.0

- **Complete UI Redesign** — Built from a unified Indigo Design System with soft pastel surfaces, floating pill bottom navigation, and a pinned header across all tabs.
- **Smart Expense Insights** — Dynamic, multi-color insight banner on the Home dashboard that analyzes your expense history (month-over-month savings, spending spikes, overdue/upcoming bills, category dominance, recurring expenses) with matching icons and tap-to-cycle interaction.
- **Splash Screen with Guest Mode** — Sign in with Google to auto-sync your profile and Google Drive backup, or tap **Continue without signing in** to use the app offline with zero personal data required.
- **Profile Management** — New **Edit Profile** screen with persistent local storage and automatic Google account profile sync (name, email, avatar).
- **Modern Motion & Micro-Animations** — Directional shared-axis tab transitions, sliding pill segmented controls, animated currency/stat counters, radial donut chart sweep, pop-scale checkboxes with haptic feedback, `Hero` avatar transitions, and fluid `StretchMotion` swipe actions.

---

## 🚀 Features

| Module | Highlights |
| :--- | :--- |
| **Overview Dashboard** | Pinned header, **Your Finance** summary card with smart multi-color insights, live overview cards for Tasks/Grocery/Wishlist, and 1-tap **Quick Actions**. |
| **Finance Manager** | Sliding **Expenses** / **To Pay** views, monthly selector, left-accented summary hero card, swipe-to-pay/delete transactions, and an animated **Spending by Category** donut chart. |
| **Task Manager** | Search, interactive `Total` / `Pending` / `Done` filter cards, priority & status badges, Focus Mode timer prompt, and Weekly Summary trends. |
| **Cart Manager (Grocery)** | Search, `Total` / `Remaining` / `Purchased` stat cards, quick checkbox toggling, quantity & category tracking, and swipe actions. |
| **Wishlist Manager** | Track desired items with price (`LKR`), category chips, external product links, notes, and purchased status. |
| **Settings & Cloud Sync** | Google Drive App Data backup & sync, **Edit Profile**, **Dark / Light / System** theme switching, and one-tap data refresh. |

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart `^3.10.1`)
- **State Management:** `provider`
- **Local Storage:** `sqflite` (SQLite) & `flutter_secure_storage`
- **Cloud Sync & Auth:** `google_sign_in`, `googleapis` (Google Drive `drive.appdata`), `connectivity_plus`
- **UI & Utilities:** `flutter_slidable`, `intl`, `uuid`, `url_launcher`

---

## 📂 Project Structure

```text
lib/
├── main.dart                         # App bootstrap & Provider setup
├── app.dart                          # MaterialApp, theme & routing
├── core/
│   ├── constants/app_colors.dart     # Design System color tokens
│   ├── database/                     # SQLite helper & schema
│   ├── routes/app_routes.dart        # Animated route transitions
│   ├── sync/services/                # Google Drive sync manager
│   └── theme/app_theme.dart          # Light & Dark ThemeData
├── features/
│   ├── splash/                       # Splash screen (Google + Guest)
│   ├── home/                         # Dashboard, fixed header, floating nav
│   ├── finance/                      # Expenses, To Pay, donut chart & insight analyzer
│   ├── tasks/                        # Task Manager & Add/Edit forms
│   ├── grocery/                      # Cart Manager & Add/Edit forms
│   ├── wishlist/                     # Wishlist Manager & Add/Edit forms
│   └── sync/                         # Cloud Sync setup screen
├── settings/                         # Settings, Edit Profile, Theme & Profile providers
└── shared/widgets/                   # Reusable animations, forms, avatar & backdrop
```

---

## ⚡ Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (installed in a path **without spaces**, e.g. `C:\src\Flutter` on Windows)
- Android Studio / Android Emulator or physical Android device

### Run Locally

```bash
# 1. Clone the repository
git clone https://github.com/Nuwan-Wi/Productivity-App.git
cd Productivity-App

# 2. Install dependencies
flutter pub get

# 3. Launch on a connected device or emulator
flutter run
```

---

## ☁️ Google Drive Sync Setup (Optional)

The app works **100% offline** in Guest mode. If you want to test **Sign in with Google** and **Google Drive Sync** on your own debug build:

1. Open [Google Cloud Console](https://console.cloud.google.com/) → **APIs & Services** → enable **Google Drive API**.
2. Go to **Credentials** → **+ Create Credentials** → **OAuth client ID** → **Android**.
3. Enter:
   - **Package name:** `com.example.productivity_app`
   - **SHA-1 fingerprint:** Generate yours with:
     ```bash
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
4. Under **OAuth consent screen** → **Test users**, add the Gmail account you use on the emulator/device.
5. Wait a few minutes for Google OAuth changes to propagate, then tap **Sign in with Google**.

---

## 📝 Notes

- **App Version:** `2.0.0` (`pubspec.yaml` & Settings → About)
- **Privacy:** All task, grocery, wishlist, finance, and profile data is stored locally on your device. Cloud sync is strictly opt-in and uses your private Google Drive `appDataFolder`.


