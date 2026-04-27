# LearningGuided — Flutter Mobile App
> تطبيق موبايل لتوجيه المبتدئين لتعلم البرمجة

---

## 🎨 Design System

| Token | Value | Usage |
|-------|-------|-------|
| `bgPrimary` | `#080B10` | Scaffold background |
| `bgSecondary` | `#0D1117` | Cards, BottomNav |
| `bgTertiary` | `#161B22` | Inputs, elevated |
| `primary` | `#F5C518` | Buttons, active nav |
| `accentGreen` | `#00C896` | Online, success |
| `accentRed` | `#FF4757` | Error, overdue |
| `terminalGreen` | `#4AF626` | Terminal [DONE] |
| `terminalCyan` | `#7FDBFF` | Terminal [AUTH] |

**Fonts:**
- `JetBrains Mono` → Terminal / code / numbers
- `Cairo` → Arabic UI text

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── theme/
│   │   ├── app_colors.dart        ✅ Full color system
│   │   ├── app_text_styles.dart   ✅ Typography
│   │   └── app_theme.dart         ✅ MaterialTheme
│   ├── constants/
│   │   └── app_constants.dart     ✅ Routes, keys, enums
│   ├── network/                   🔜 Dio client, interceptors
│   ├── services/                  🔜 Socket, notifications
│   └── utils/                     🔜 Helpers, extensions
│
├── data/
│   ├── models/
│   │   └── models.dart            ✅ JSON serializable models
│   ├── repositories/              🔜 Repository implementations
│   └── datasources/
│       ├── remote/                🔜 API calls (Dio/Retrofit)
│       └── local/                 🔜 Hive / SharedPreferences
│
├── domain/
│   ├── entities/
│   │   └── entities.dart          ✅ User, Team, Message, Task, Notification, Progress
│   ├── repositories/              🔜 Abstract interfaces
│   └── usecases/                  🔜 Business logic
│
├── presentation/
│   ├── blocs/
│   │   ├── auth/
│   │   │   └── auth_bloc.dart     ✅ Login, Register, Logout, Check
│   │   ├── chat/
│   │   │   └── chat_bloc.dart     ✅ WebSocket, History, Send, Read
│   │   ├── task/
│   │   │   └── task_bloc.dart     ✅ Load, Create, Update, Delete, Filter
│   │   ├── notification/
│   │   │   └── notification_bloc.dart ✅ Load, Mark Read, Receive Push
│   │   └── progress/              🔜 Progress BLoC
│   │
│   ├── pages/
│   │   ├── auth/
│   │   │   ├── splash_page.dart   ✅ stub
│   │   │   ├── login_page.dart    ✅ stub → 🔜 full UI
│   │   │   └── register_page.dart ✅ stub → 🔜 full UI
│   │   ├── dashboard/             🔜 Main dashboard with stats
│   │   ├── profile/               🔜 Profile with streak, XP, activity
│   │   ├── progress/              🔜 Terminal-style progress report
│   │   ├── team/                  🔜 Team info + members
│   │   ├── chat/                  🔜 Real-time group chat
│   │   ├── tasks/                 🔜 Task board (kanban-style)
│   │   └── notifications/         🔜 Notification center
│   │
│   ├── widgets/                   🔜 Reusable UI components
│   └── navigation/
│       ├── app_router.dart        ✅ GoRouter with ShellRoute
│       └── main_shell.dart        ✅ Bottom nav with badge
│
└── main.dart                      ✅ MultiBlocProvider entry point
```

---

## 🚀 Pages Roadmap

### Phase 1 — Core Screens
- [ ] `LoginPage` — Terminal-styled login form
- [ ] `DashboardPage` — Stats, greeting, quick actions
- [ ] `ProfilePage` — Avatar, streak, XP, activity heatmap
- [ ] `ProgressPage` — Terminal report style

### Phase 2 — Team Features
- [ ] `TeamPage` — Members list, leader badge
- [ ] `ChatPage` — Real-time WebSocket chat
- [ ] `TasksPage` — Kanban board with filter tabs
- [ ] `TaskDetailPage` — Detail + status change

### Phase 3 — Notifications & Polish
- [ ] `NotificationsPage` — Grouped by type
- [ ] Push notification setup (FCM)
- [ ] Animations & transitions
- [ ] Offline support (Hive caching)

---

## 🔧 State Management (BLoC)

```
AuthBloc         → Login, Register, Logout, Token check
ChatBloc         → WebSocket connect, message history, send, typing
TaskBloc         → CRUD tasks, status updates, filter
NotificationBloc → FCM push, in-app, mark read
ProgressBloc     → (next) fetch user progress stats
```

---

## 📦 Key Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `go_router` | Navigation with ShellRoute |
| `dio` | HTTP client |
| `socket_io_client` | Real-time chat |
| `firebase_messaging` | Push notifications |
| `flutter_local_notifications` | Local notification display |
| `hive` | Local cache |
| `get_it` | Dependency injection |

---

## 🎯 Next Steps (بعد الهيكل)

1. **أضف الـ fonts** → `assets/fonts/` (Cairo + JetBrains Mono)
2. **شغّل:** `flutter pub get`
3. **الخطوة التالية:** ابنِ `LoginPage` أو `DashboardPage`
