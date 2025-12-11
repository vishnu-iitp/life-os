# LifeOS 🚀

A modern, high-performance productivity and goal-tracking application built with Flutter.

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)
![Dart](https://img.shields.io/badge/Dart-3.x-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### 📊 Smart Dashboard
- Today's Focus view with task prioritization
- Visual progress bars for ongoing goals
- Weekly overview with completion statistics
- Quick actions for common tasks

### 📥 CSV Import Engine
- Intelligent CSV parsing with column detection
- Auto-generate plans from spreadsheets
- Support for categories, goals, frequencies, and subtasks
- Flexible column aliases for compatibility

### 🎯 Goal & Task Management
- Full CRUD operations for goals and tasks
- Priority levels (Low, Medium, High, Critical)
- Frequency options (Daily, Weekly, Monthly, One-time)
- Progress tracking with visual indicators

### 📈 Analytics & Insights
- Completion rate charts over time
- Category-based statistics
- Streak tracking
- (Future) AI-powered productivity insights

### 🎨 Notion-Inspired Design
- Clean, minimalist interface
- Card-based layout
- Light and Dark mode support
- Material 3 theming

### 💻 Platform Optimizations
- **Linux Desktop**: Keyboard shortcuts, window resizing, desktop-native feel
- **Android**: Touch responsiveness, haptic feedback, mobile layout adaptation

## 🏗️ Architecture

This project follows **Clean Architecture** principles:

```
lib/
├── core/                    # Shared utilities and constants
│   ├── constants/          # App constants and enums
│   ├── error/              # Error handling (failures, exceptions)
│   ├── extensions/         # Dart extension methods
│   └── utils/              # Utility classes
│
├── data/                    # Data layer
│   ├── dto/                # Data Transfer Objects
│   ├── models/             # Isar database models
│   └── services/           # Database, CSV, and other services
│
├── presentation/            # UI layer
│   ├── pages/              # Screen widgets
│   ├── providers/          # Riverpod state management
│   ├── theme/              # App theming
│   └── widgets/            # Reusable UI components
│
└── main.dart               # App entry point
```

## 🛠️ Tech Stack

| Category | Technology |
|----------|-----------|
| Framework | Flutter (Latest Stable) |
| State Management | Riverpod |
| Local Database | Isar |
| Charts | fl_chart |
| CSV Parsing | csv package |
| UI | Material 3 |

## 📦 Installation

### Prerequisites
- Flutter SDK (^3.10.0)
- Dart SDK (^3.0.0)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/life_os.git
   cd life_os
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Isar schema files**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   
   For Linux:
   ```bash
   flutter run -d linux
   ```
   
   For Android:
   ```bash
   flutter run -d android
   ```

## 📋 CSV Format

The app accepts CSV files with the following columns:

| Column | Required | Description | Example |
|--------|----------|-------------|---------|
| Category | ✅ | Goal category | "Studies", "Health" |
| Goal | ✅ | Goal title | "Learn Flutter" |
| Frequency | ✅ | How often | "Daily", "Weekly" |
| Deadline | ❌ | Target date | "2024-03-01" |
| Subtasks | ❌ | Semi-colon separated | "Task 1; Task 2" |
| Priority | ❌ | Importance level | "High", "Medium", "Low" |
| Description | ❌ | Additional details | "Master mobile dev" |
| Target_Value | ❌ | Measurable target | "100" |
| Target_Unit | ❌ | Unit of measurement | "hours", "km" |

### Sample CSV
See `assets/sample_goals.csv` for a complete example.

## ⌨️ Keyboard Shortcuts (Desktop)

| Shortcut | Action |
|----------|--------|
| `Ctrl+N` | New Task |
| `Ctrl+G` | New Goal |
| `Ctrl+I` | Import CSV |
| `Ctrl+,` | Open Settings |
| `Ctrl+B` | Toggle Sidebar |

## 🔮 Roadmap

- [ ] Cloud sync with Firebase
- [ ] AI-powered insights and suggestions
- [ ] Calendar integration
- [ ] Pomodoro timer
- [ ] Habit tracking
- [ ] Export to PDF/JSON
- [ ] Multi-language support
- [ ] Widgets for Android/Linux

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Inspired by Notion's clean design philosophy
- Built with Flutter's amazing cross-platform capabilities
- Powered by Isar for blazing-fast local storage
