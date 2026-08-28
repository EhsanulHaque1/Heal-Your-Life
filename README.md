# HealYourLife

A comprehensive health and wellness companion app built with Flutter. **HealYourLife** helps users track their physical health, manage medications, and access emergency information in one centralized location.

## 🚀 Features

*   **Pill Reminder:** Schedule and receive notifications for medications using local notifications.
*   **BMI/BMR Calculator:** Calculate Body Mass Index and Basal Metabolic Rate to monitor fitness levels.
*   **User Profile Management:** Personalized setup including height, weight, and profile picture support (compatible with Mobile and Web).
*   **Emergency Info:** Quick access to vital health information and emergency contacts.
*   **Persistent Storage:** Uses `shared_preferences` to save user data and application state locally.
*   **Cross-Platform Image Handling:** Custom logic to handle profile images across Mobile (file system) and Web (Base64) platforms.

## 🛠️ Tech Stack

*   **Framework:** [Flutter](https://flutter.dev/)
*   **Language:** [Dart](https://dart.dev/)
*   **State Management:** Modern `StatefulWidget` patterns.
*   **Local Storage:** [shared_preferences](https://pub.dev/packages/shared_preferences)
*   **Notifications:** [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)

## 📋 Prerequisites

Before running the project, ensure you have:
*   [Flutter SDK](https://docs.flutter.dev/get-started/install) (Stable channel)
*   Android Studio or VS Code with Flutter extensions.
*   An Android/iOS emulator or a physical device.

## ⚙️ Installation & Setup

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/your-username/Heal-Your-Life.git
    cd Heal-Your-Life

lib/
├── main.dart                 # App entry point, HomeScreen, and Theme
├── profile_screen.dart       # User profile view and editing
├── splash_screen.dart        # Initial loading screen
├── user_setup_screen.dart    # First-time user onboarding
├── bmi_bmr_calculator_screen.dart
├── pill_reminder_screen.dart
├── emergency_info_screen.dart
└── services/
└── notification_service.dart # Local notification logic