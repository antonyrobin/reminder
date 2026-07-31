# 🔔 Task & Reminder Hub (Offline Mobile & Web App)

A production-grade, offline-first mobile (Android, iOS) and web application for reminder and task management built with **Flutter**, **BLoC State Management**, and **Firebase Cloud Synchronization**.

---

## 🌟 Key Features

### 1. 🔔 Comprehensive Reminder Creation
- **Priority Levels**: Critical, High, Medium, Low, None (with visual badges).
- **Time Modes**: Full-day events or specific time scheduling with time pickers.
- **Lead Time Alerts**: Reminder lead time before event (At time, 5m, 15m, 30m, 1h, 2h, 1d, 2d, 1w).
- **Sound Alerts & Notifications**: Built-in sound configurations (Classic Chime, Gentle Bell, Digital Alarm, Radar Alert, Cosmic Beep).
- **Recurrence / Repeat Patterns**: Daily, Every Nth Day (custom interval), Weekly, Monthly, Quarterly, Half-Yearly, and Annually.

### 2. ✅ Task Tracking & Progress Bar
- **Task Types**: Create dedicated tasks with due dates.
- **Status Workflow**: Not Started ➔ In Progress ➔ On Hold ➔ Completed ➔ Cancelled.
- **Completion Progress Bar**: Interactive completion % slider (0% to 100%) with animated progress bars.
- **Kanban Board & List Views**: Toggle between status-based Kanban Board columns and grouped list views.

### 3. 📊 Visual Dashboard & Interactive Charts
- **KPI Summary Cards**: Real-time counters for Total Reminders, Completed Tasks, Overdue Items, and Active Day Streak 🔥.
- **Productivity Trend Line Chart**: Built with `fl_chart` for weekly completion trends.
- **Priority Distribution Donut Chart**: Visual pie chart breakdown of critical/high/medium items.

### 4. 📈 Advance Filter Reports
- **Advance Filter Panel**: Filter by Date Range, Priority Level, Task Status, Item Type, Category, or Search Query.
- **Data Table**: Paginated, sortable data table for deep-dive reporting.
- **Export Capabilities**: Simulated one-click export to CSV / PDF format.

### 5. 📅 Calendar Schedule
- **Integrated Calendar**: Powered by `table_calendar` for month, week, and day grid views.
- **Event Markers**: Visual indicators for days with scheduled reminders and priority color dots.

### 6. 📱 Best UI / UX & Responsive Design
- **Theme Modes**: 
  - ☀️ Clean Light Theme
  - 🌙 Deep Dark Theme
  - 🌌 **Midnight Aurora (Special Neon Theme)** — Cyberpunk aesthetic with glassmorphic cards and ambient lighting.
- **Responsive Layout**: Smooth navigation across Mobile, Tablet, and Web viewports.
- **Multi-Language (i18n)**: Out-of-the-box support for English 🇺🇸, Spanish 🇪🇸, French 🇫🇷, German 🇩🇪, Hindi 🇮🇳, and Chinese 🇨🇳.

### 7. 💾 Offline-First Architecture & Firebase Sync
- **Local Source of Truth**: All operations (Create, Edit, Delete, Toggle Progress) save instantly to local storage for zero latency.
- **Firebase Delta Sync**: Syncs automatically when device comes online using queue-based delta synchronization.
- **Firebase Auth & Guest Mode**:
  - **Firebase Auth**: Google Sign-In, Email/Password, and Apple Sign-In.
  - **Guest Mode**: Offline-only guest experience (with clear indicators that multi-user sharing requires account sign-in).
- **Multi-User Sharing**: Signed-in users can share reminders/tasks with family or colleagues via email.

---

## 🛠️ Developer Setup & Local Execution

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.29.0 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / Xcode (for mobile emulators)
- Docker (optional for containerized web deployment)

### 1. Clone & Install Dependencies
```bash
git clone https://github.com/your-username/reminder.git
cd reminder

# Get Flutter dependencies
flutter pub get
```

### 2. Run the App Locally
```bash
# Run on Chrome (Web)
flutter run -d chrome

# Run on Android Emulator / Physical Device
flutter run -d android

# Run on iOS Simulator
flutter run -d ios
```

### 3. Static Code Analysis & Tests
```bash
# Run linter checks
flutter analyze

# Run unit and widget tests
flutter test
```

---

## 📦 Building for Production

### Mobile (Android & iOS)
```bash
# Build Android APK
flutter build apk --release

# Build Android App Bundle (AAB)
flutter build appbundle --release

# Build iOS App Store Bundle
flutter build ipa --release
```

### Web
```bash
flutter build web --release
```

---

## 🐳 Docker Deployment

You can containerize and serve the Flutter Web app using Nginx in Docker:

```bash
# Build the Docker image
docker build -t task-reminder-app .

# Run the container on port 8080
docker run -d -p 8080:80 task-reminder-app
```
Access the application at `http://localhost:8080`.

---

## 🚀 Deploying to Firebase Hosting

### 1. Install Firebase CLI
```bash
npm install -g firebase-tools
firebase login
```

### 2. Initialize Firebase in the Project
```bash
firebase init hosting
```
- Select your Firebase project (or create one on Spark Plan free tier).
- Set `build/web` as the public directory.
- Configure as a single-page app (say **Yes**).

### 3. Build & Deploy
```bash
flutter build web --release
firebase deploy --only hosting
```

### 4. Custom Domain Setup (Optional / Future)
1. Go to **Firebase Console** ➔ **Hosting**.
2. Click **Add Custom Domain**.
3. Enter your domain (e.g. `reminder.yourdomain.com`) and add the provided TXT & A DNS records to your domain provider.

---

## 🏛️ Project Architecture (Clean Architecture + Feature-First BLoC)

```
lib/
├── app.dart                       # App main shell & MultiBlocProvider
├── main.dart                      # App entry point & service initialization
├── core/
│   ├── constants/                 # Colors, Enums, Strings
│   ├── theme/                     # Light, Dark, & Special Neon Aurora themes
│   ├── i18n/                      # Multi-language translations
│   ├── services/                  # Local Storage, Firebase Sync Engine, Notifications
│   └── widgets/                   # GlassCard, PriorityBadge, CustomProgressBar, SyncIndicator
├── models/
│   ├── reminder_model.dart        # Core Reminder & Task data model
│   ├── category_model.dart        # Category model with defaults
│   ├── user_model.dart            # Auth & Guest user profile model
│   └── report_filter_model.dart   # Advanced filter parameters model
└── features/
    ├── auth/                      # Auth BLoC & Login page
    ├── reminder/                  # Reminder BLoC, list view, modal editor
    ├── task/                      # Task list view & Kanban board
    ├── dashboard/                 # Analytics dashboard with fl_chart widgets
    ├── reports/                   # Advance filter reports & table export
    ├── calendar/                  # Table calendar integration
    └── settings/                  # Appearance, language, and sync configuration
```

---

## 📄 License
This project is open-source and available under the [MIT License](LICENSE).
