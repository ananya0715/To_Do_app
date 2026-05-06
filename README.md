# ✅ My Tasks — Flutter To-Do App

A polished, feature-rich Flutter to-do app with local notifications, persistent storage, filters, and search.

---

## 📦 Features

| Feature | Details |
|---|---|
| **CRUD** | Create, read, update, delete tasks |
| **Local Storage** | SharedPreferences — survives app restarts |
| **Due Date & Time** | Pick exact date + time for every task |
| **Priority Levels** | Low / Medium / High with color coding |
| **Filters** | All / Pending / Completed / Overdue tabs |
| **Search** | Full-text search across title + description |
| **Notifications** | Scheduled at due time + 15-min warning |
| **Overdue Alerts** | Immediate notification for overdue tasks on app launch |
| **Swipe Actions** | Swipe right → complete, swipe left → delete |
| **Progress Bar** | Live completion % tracker |
| **Stats Dashboard** | Total / Done / Pending / Overdue counts |

---

## 🚀 Quick Setup

### 1. Prerequisites
- Flutter SDK ≥ 3.0.0
- Android Studio or VS Code with Flutter extension
- Android device/emulator (API 21+) or iOS device/simulator

### 2. Install dependencies
```bash
cd todo_app
flutter pub get
```

### 3. Run the app
```bash
flutter run
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── theme.dart                   # Color palette & ThemeData
├── models/
│   └── task.dart               # Task data model + JSON serialization
├── services/
│   ├── notification_service.dart  # flutter_local_notifications wrapper
│   └── storage_service.dart       # SharedPreferences wrapper
├── providers/
│   └── task_provider.dart      # State management (ChangeNotifier)
├── screens/
│   ├── home_screen.dart        # Main task list screen
│   └── task_form_screen.dart   # Create / Edit task screen
└── widgets/
    ├── task_card.dart          # Swipeable task list item
    ├── stats_bar.dart          # Summary stats + progress bar
    └── filter_bar.dart         # Horizontal filter chips
```

---

## 📦 Dependencies

```yaml
shared_preferences: ^2.2.2      # Local key-value storage
flutter_local_notifications: ^17.0.0  # Scheduled notifications
timezone: ^0.9.4               # Timezone handling for notifications
provider: ^6.1.1               # State management
uuid: ^4.3.3                   # Unique task IDs
intl: ^0.19.0                  # Date formatting
```

---

## 🔔 Notifications Setup

### Android
The `AndroidManifest.xml` already includes:
- `POST_NOTIFICATIONS` permission (Android 13+)
- `SCHEDULE_EXACT_ALARM` for precise scheduling
- `RECEIVE_BOOT_COMPLETED` to restore notifications after reboot
- Required receiver declarations for `flutter_local_notifications`

### iOS
Permissions are requested at runtime via:
```dart
DarwinInitializationSettings(
  requestAlertPermission: true,
  requestBadgePermission: true,
  requestSoundPermission: true,
)
```

No `Info.plist` changes needed for basic local notifications.

### How notifications work
1. When a task is created/updated → a notification is **scheduled at the due time**
2. A **15-minute warning** notification is also scheduled if there's time
3. On app launch → any **overdue tasks trigger an immediate** notification
4. Completing a task → **cancels all its notifications**

---

## 🎨 UI Design

- **Dark theme** with purple accent (`#6C63FF`)
- Priority colors: Green (Low) → Orange (Medium) → Red (High)
- Overdue tasks glow red and sort to the top
- Swipe gestures for quick actions (no need to open task)
- Animated progress bar and completion states

---

## 🤖 State Flow

```
TaskProvider (ChangeNotifier)
    │
    ├── addTask()     → save to SharedPreferences + schedule notification
    ├── updateTask()  → update storage + reschedule notification
    ├── toggleComplete() → update storage + cancel/reschedule notification
    ├── deleteTask()  → remove from storage + cancel notification
    │
    └── filteredTasks (getter)
            ├── Apply FilterType (all/pending/completed/overdue)
            ├── Apply search query
            └── Sort (overdue first → by due date → completed last)
```

---

## ⚠️ Notes

- **Android 12+**: The app requests `SCHEDULE_EXACT_ALARM`. On some devices, you may need to manually grant "Alarms & Reminders" permission in Settings.
- **Background notifications**: Notifications will fire even when the app is closed/killed.
- **Data persistence**: All tasks are stored locally using SharedPreferences. No internet required.
- **No backend**: Fully offline — data lives on-device only.
