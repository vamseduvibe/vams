# EduVibe Learning App

A comprehensive Flutter-based learning platform designed for students, teachers, administrators, managers, and sales teams.

## 🎨 Design System

### Color Scheme
- **Primary Color**: `#BF4080` (App bar and primary elements)
- **Primary Dark**: `#C51571` (Font color and emphasis)
- **Secondary**: `#4A90E2` (Accent elements)
- **Success**: `#4CAF50` (Positive actions)
- **Warning**: `#FF9800` (Caution elements)
- **Error**: `#F44336` (Error states)

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Main app widget
├── core/                     # Core functionality
│   ├── constants/           # App constants
│   ├── services/            # Firebase and other services
│   ├── utils/               # Utility functions
│   ├── theme/               # App theming
│   └── widgets/             # Reusable widgets
├── models/                  # Data models
├── modules/                 # Feature modules
│   ├── auth/               # Authentication
│   ├── student/            # Student features
│   ├── teacher/            # Teacher features
│   ├── admin/              # Admin features
│   ├── manager/            # Manager features
│   ├── sales/              # Sales features
│   ├── notifications/      # Notifications
│   └── reports/            # Reports and analytics
├── providers/              # State management
└── routes/                 # App routing
```

## 🚀 Features

### Authentication
- Email/Password authentication
- Phone number authentication
- Role-based access control
- Password reset functionality

### Student Features
- Course enrollment and management
- Lesson viewing and progress tracking
- Quiz taking and results
- Progress analytics
- Parent view access

### Teacher Features
- Course creation and management
- Lesson upload and organization
- Quiz creation and management
- Student progress monitoring
- Content approval workflow

### Admin Features
- User management
- Course approval and management
- Platform analytics
- System configuration
- Content moderation

### Manager Features
- Team performance monitoring
- Sales reports and analytics
- Operational oversight
- Performance metrics

### Sales Features
- Customer management
- Sales tracking
- Lead management
- Revenue analytics

## 🛠️ Technology Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **Backend**: Firebase
  - Authentication
  - Firestore Database
  - Cloud Storage
  - Cloud Messaging
- **UI Components**: Material Design 3
- **Charts**: FL Chart
- **Image Handling**: Cached Network Image
- **File Handling**: File Picker, Image Picker

## 📱 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 2.18 or higher
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd eduvibe_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project
   - Add your app to Firebase
   - Download and add the configuration files:
     - `google-services.json` (Android)
     - `GoogleService-Info.plist` (iOS)
     - `firebase_options.dart` (Web)

4. **Run the app**
   ```bash
   flutter run
   ```

## 🎯 User Roles

### Student
- Access to enrolled courses
- View lessons and take quizzes
- Track learning progress
- Receive notifications

### Teacher
- Create and manage courses
- Upload lesson content
- Create quizzes and assessments
- Monitor student progress

### Admin
- Manage all users and content
- Approve course publications
- View platform analytics
- System configuration

### Manager
- Oversee team performance
- View operational reports
- Manage sales metrics

### Sales
- Manage customer relationships
- Track sales activities
- Generate sales reports

## 🎨 Customization

### Colors
Update the color scheme in `lib/core/theme/colors.dart`:

```dart
class AppColors {
  static const Color primary = Color(0xFFBF4080);
  static const Color primaryDark = Color(0xFFC51571);
  // ... other colors
}
```

### Theme
Modify the app theme in `lib/core/theme/app_theme.dart`:

```dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      // ... theme configuration
    );
  }
}
```

## 📊 State Management

The app uses Provider for state management with the following providers:

- `AuthProvider`: Authentication state
- `UserProvider`: User data management
- `CourseProvider`: Course data and operations
- `NotificationProvider`: Notification management
- `ThemeProvider`: Theme state management

## 🔐 Security

- Firebase Authentication for secure user management
- Role-based access control
- Secure data storage with Firestore
- Input validation and sanitization

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Desktop (Windows, macOS, Linux)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## 🔄 Version History

- **v1.0.0**: Initial release with core features
- Basic authentication and role management
- Student dashboard implementation
- Course management foundation

---

**EduVibe Learning App** - Empowering education through technology.
