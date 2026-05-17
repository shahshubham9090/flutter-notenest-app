# 📒 NoteNest — Flutter Notes App

A beautifully crafted Flutter Notes App built as a technical assessment. Features a premium dark/light UI with staggered animations, local Hive storage, and Provider state management.

---

## ✨ Features

| Feature | Details |
|---|---|
| 🔐 Auth UI | Login & Signup with email/password validation |
| 📝 Notes | Create, view, edit, delete notes with title + description + date |
| 💾 Local Storage | **Hive** (fast, NoSQL, offline-first) |
| 🔍 Search | Real-time search by note title |
| 🌓 Theme | Dark & Light mode with persistence (SharedPreferences) |
| 🧠 State Mgmt | **Provider** (ChangeNotifier) |
| ❤️ Favorites | Mark/unmark favorite notes, filter by favorites |
| 🎨 Color Picker | 8 gradient accent colors per note |
| 🚀 Animations | Splash, staggered list, scale press, page transitions, FAB rotation |

---

## 🗂 Project Structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   ├── note_model.dart              # Hive-annotated Note model
│   └── note_model.g.dart            # Hive type adapter
├── providers/
│   ├── auth_provider.dart           # Form validation state
│   ├── notes_provider.dart          # CRUD, search, favorites
│   └── theme_provider.dart          # Light/Dark toggle + persistence
├── services/
│   └── hive_service.dart            # Hive box operations
├── theme/
│   └── app_theme.dart               # Material 3 dark + light themes
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   └── notes/
│       ├── notes_list_screen.dart   # Main screen with search + filter
│       ├── add_edit_note_screen.dart
│       └── note_detail_screen.dart
└── widgets/
    ├── note_card.dart
    ├── custom_text_field.dart
    └── empty_state.dart
```

---

## 🛠 Tech Stack

- **Flutter** 3.x / Dart 3.x
- **State Management**: Provider 6.x
- **Local Storage**: Hive 2.x + hive_flutter
- **Fonts**: Google Fonts (Poppins)
- **Animations**: flutter_staggered_animations
- **Utilities**: intl, uuid, shared_preferences

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK ≥ 3.5.3
- Dart SDK ≥ 3.5.3
- Android Studio / VS Code with Flutter extension

### Installation

```bash
# Clone the repository
git clone <your-repo-url>
cd flutter_notes_app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

> **Note**: The Hive adapter (`note_model.g.dart`) is pre-generated and included in the repo — no need to run `build_runner`.

---

## 🔐 Validation Rules

| Field | Rule |
|---|---|
| Email | Valid email format (regex) |
| Password | Minimum 8 characters, ≥1 letter, ≥1 number |
| Confirm Password | Must match password |
| Name | Minimum 2 characters |
| Note Title | Required, max 100 characters |

---

## 🎨 Design Highlights

- **Deep Purple** (`#7C4DFF`) dark theme seed color
- **Material 3** color system
- **Poppins** typeface throughout
- 8 gradient accent colors for note personalization
- Collapsing gradient SliverAppBar on note detail
- Elastic bounce-in empty state animation
- Press-scale micro-animation on note cards

---

## 📸 Screenshots

> Run the app and navigate through:
> 1. Splash Screen → Login → Notes List → Add Note → Note Detail

---

## 📦 APK Build

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 👤 Author

Built as a Flutter Technical Assessment.
