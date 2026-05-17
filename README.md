# 🦉 Note Nest

**Note Nest** is a premium, production-ready Flutter notes application inspired by an intelligent owl mascot. It is designed to be a secure "nest" for storing thoughts, ideas, and tasks, featuring a stunning modern UI, smooth animations, and robust local storage.

---

## ✨ Key Features

### 🔐 Authentication (UI & Validation)
- Beautiful Login and Signup screens wrapped in **Glassmorphism** containers.
- Robust form validation (Email regex, Password complexity: 8+ chars, 1 letter, 1 number).
- Real-time password visibility toggles and seamless keyboard state management.

### 📝 Notes Management (CRUD)
- Create, Read, Update, and Delete notes.
- Notes are safely persisted locally using **Hive** (fast, NoSQL database).
- Each note automatically saves exact creation and modification timestamps.

### 📌 Pinning & ❤️ Favorites
- **Pin Notes**: Tap the pin icon to stick important notes to the absolute top of your list.
- **Favorites**: Mark notes as favorites and easily filter the grid to only show your favorite ideas.

### 🎨 Premium UI & Animations
- **Masonry Grid**: Notes elegantly arrange themselves in a dynamic Pinterest-style grid based on content size.
- **Hero Transitions**: Tap a note card and watch it seamlessly expand into the full detail screen.
- **Lottie Animations**: The app features beautiful, intelligent owl animations on the Splash screen and Empty States.
- **Micro-Animations**: Staggered list loading, bouncing empty states, and button press scaling.

### 🌓 Theming
- Built using **Material 3** guidelines with a deep purple accent.
- Fully supports both **Dark Mode** and **Light Mode**, instantly toggled and saved locally so the app remembers your preference.

---

## 🛠 Tech Stack

- **Framework**: Flutter 3.x / Dart 3.x
- **State Management**: `provider` (Clean, decoupled architecture)
- **Database**: `hive` & `hive_flutter`
- **Animations**: `lottie`, `flutter_staggered_animations`, native `Hero` widgets
- **Typography**: `google_fonts` (Poppins)
- **Layouts**: `flutter_staggered_grid_view`
- **Utilities**: `intl` (date formatting), `shared_preferences` (theme saving), `uuid` (unique IDs)

---

## 🗂 Architecture Breakdown

The project follows a clean architectural pattern to ensure scalability:

```text
lib/
├── models/         # Hive database objects (Note)
├── providers/      # Business logic & State (NotesProvider, AuthProvider, ThemeProvider)
├── screens/        # UI Pages (Splash, Login, NotesList, AddEditNote, NoteDetail)
├── services/       # Database access layer (HiveService)
├── theme/          # App-wide color tokens and Dark/Light Mode definitions
└── widgets/        # Reusable UI components (NoteCard, CustomTextField, EmptyState)
```

---

## 🚀 Getting Started

### 1. Prerequisites
- **Flutter SDK**: 3.5.3 or higher.
- A physical device or emulator to run the app.

### 2. Installation
Clone the repository and install dependencies:

```bash
git clone https://github.com/shahshubham9090/flutter-notenest-app.git
cd flutter-notenest-app
flutter pub get
```

### 3. Database Generation (Optional)
The Hive model adapter (`note_model.g.dart`) is already generated and pushed to the repository. However, if you ever modify the `Note` model in `lib/models/note_model.dart`, you must run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the App
```bash
flutter run
```

---

## 📱 Build for Production (Android APK)

To build a release-ready APK to install on your Android device:

```bash
flutter build apk --release
```
*The generated APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.*

---

## 🦉 About the "Note Nest" Mascot
The app uses an **Intelligent Owl Mascot** theme to represent wisdom and memory. You will see the owl icon prominently on your device's home screen, gently greeting you on the splash screen, and accompanying you when your note nest is empty!
