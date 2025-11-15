# 🏗️ EduVibe Learning App - Clean Architecture

## 📂 Complete Folder Structure

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # Main app widget
├── firebase_options.dart              # Firebase configuration
│
├── core/                              # Core functionality (shared)
│   ├── constants/
│   │   ├── route_constants.dart      # Route names
│   │   ├── api_constants.dart        # API endpoints
│   │   ├── app_constants.dart        # App-wide constants
│   │   └── user_roles.dart           # User role definitions
│   │
│   ├── theme/
│   │   ├── colors.dart               # Color palette (EduCom style)
│   │   ├── text_styles.dart          # Typography
│   │   ├── app_theme.dart            # Theme configuration
│   │   └── dimensions.dart           # Spacing & sizing
│   │
│   ├── services/
│   │   ├── firebase_service.dart     # Firebase helpers
│   │   ├── auth_service.dart         # Authentication service
│   │   ├── storage_service.dart      # Firebase Storage
│   │   ├── messaging_service.dart    # FCM notifications
│   │   ├── device_service.dart       # Device ID & restrictions
│   │   ├── navigation_service.dart   # Navigation helpers
│   │   └── secure_storage_service.dart # Secure data storage
│   │
│   ├── utils/
│   │   ├── validators.dart           # Form validators
│   │   ├── formatters.dart           # Data formatters
│   │   ├── helpers.dart              # Utility functions
│   │   └── date_utils.dart           # Date helpers
│   │
│   └── widgets/                      # Reusable UI components (EduCom style)
│       ├── buttons/
│       │   ├── primary_button.dart
│       │   ├── secondary_button.dart
│       │   └── icon_button.dart
│       ├── cards/
│       │   ├── course_card.dart
│       │   ├── lesson_card.dart
│       │   └── modern_card.dart
│       ├── inputs/
│       │   ├── custom_text_field.dart
│       │   └── password_field.dart
│       ├── loaders/
│       │   ├── loading_indicator.dart
│       │   └── shimmer_loader.dart
│       └── others/
│           ├── empty_state.dart
│           ├── error_widget.dart
│           └── gradient_container.dart
│
├── models/                           # Data models
│   ├── user_model.dart
│   ├── course_model.dart
│   ├── lesson_model.dart
│   ├── quiz_model.dart
│   ├── enrollment_model.dart
│   ├── device_model.dart
│   ├── notification_model.dart
│   └── sales_model.dart
│
├── providers/                        # State management (Provider)
│   ├── auth_provider.dart
│   ├── user_provider.dart
│   ├── course_provider.dart
│   ├── lesson_provider.dart
│   ├── quiz_provider.dart
│   ├── device_provider.dart
│   ├── notification_provider.dart
│   ├── sales_provider.dart
│   └── theme_provider.dart
│
├── routes/
│   └── app_router.dart               # Route configuration
│
└── modules/                          # Feature modules
    ├── auth/
    │   ├── screens/
    │   │   ├── login_screen.dart     # EduCom style login
    │   │   ├── register_screen.dart
    │   │   ├── phone_auth_screen.dart
    │   │   ├── otp_verification_screen.dart
    │   │   └── forgot_password_screen.dart
    │   ├── widgets/
    │   │   └── auth_form_field.dart
    │   └── services/
    │       └── auth_repository.dart
    │
    ├── student/
    │   ├── screens/
    │   │   ├── student_dashboard.dart      # Bottom nav
    │   │   ├── courses_screen.dart
    │   │   ├── course_detail_screen.dart
    │   │   ├── lesson_player_screen.dart   # Video player
    │   │   ├── lesson_summary_screen.dart
    │   │   ├── quiz_screen.dart
    │   │   ├── progress_screen.dart
    │   │   └── parent_view_screen.dart     # Switch to parent
    │   ├── widgets/
    │   │   ├── bottom_nav_bar.dart
    │   │   ├── course_list_item.dart
    │   │   └── progress_card.dart
    │   └── services/
    │       └── student_repository.dart
    │
    ├── parent/
    │   ├── screens/
    │   │   ├── parent_dashboard.dart
    │   │   ├── child_progress_screen.dart
    │   │   ├── payment_status_screen.dart
    │   │   └── quiz_scores_screen.dart
    │   └── widgets/
    │       └── progress_chart.dart
    │
    ├── teacher/
    │   ├── screens/
    │   │   ├── teacher_dashboard.dart
    │   │   ├── upload_lesson_screen.dart
    │   │   ├── create_quiz_screen.dart
    │   │   ├── upload_status_screen.dart   # Pending/Approved/Rejected
    │   │   └── my_courses_screen.dart
    │   ├── widgets/
    │   │   └── upload_status_card.dart
    │   └── services/
    │       └── teacher_repository.dart
    │
    ├── publish_admin/
    │   ├── screens/
    │   │   ├── publish_admin_dashboard.dart
    │   │   ├── review_content_screen.dart
    │   │   ├── approve_content_screen.dart
    │   │   └── schedule_publish_screen.dart
    │   └── widgets/
    │       └── content_review_card.dart
    │
    ├── admin/
    │   ├── screens/
    │   │   ├── admin_dashboard.dart        # Web sidebar
    │   │   ├── user_management_screen.dart
    │   │   ├── course_management_screen.dart
    │   │   ├── reports_screen.dart
    │   │   ├── notifications_screen.dart
    │   │   ├── coupon_management_screen.dart
    │   │   └── manager_assignment_screen.dart
    │   ├── widgets/
    │   │   ├── sidebar_menu.dart
    │   │   └── user_list_item.dart
    │   └── services/
    │       └── admin_repository.dart
    │
    ├── manager/
    │   ├── screens/
    │   │   ├── manager_dashboard.dart      # Web sidebar
    │   │   ├── team_performance_screen.dart
    │   │   ├── assign_targets_screen.dart
    │   │   ├── approve_coupons_screen.dart
    │   │   └── region_sales_reports_screen.dart
    │   ├── widgets/
    │   │   └── team_performance_card.dart
    │   └── services/
    │       └── manager_repository.dart
    │
    ├── sales/
    │   ├── screens/
    │   │   ├── sales_dashboard.dart
    │   │   ├── add_customer_screen.dart
    │   │   ├── apply_referral_screen.dart
    │   │   ├── my_sales_screen.dart
    │   │   └── monthly_enrollments_screen.dart
    │   └── widgets/
    │       └── sales_summary_card.dart
    │
    ├── notifications/
    │   ├── screens/
    │   │   └── notifications_list_screen.dart
    │   └── widgets/
    │       └── notification_item.dart
    │
    ├── reports/
    │   ├── screens/
    │   │   ├── reports_dashboard.dart
    │   │   ├── student_progress_report.dart
    │   │   ├── quiz_performance_report.dart
    │   │   └── sales_tracking_report.dart
    │   └── services/
    │       └── export_service.dart         # Excel/PDF export
    │
    ├── common/
    │   ├── screens/
    │   │   ├── profile_screen.dart
    │   │   ├── settings_screen.dart
    │   │   ├── search_screen.dart
    │   │   └── about_screen.dart
    │   └── widgets/
    │       └── profile_avatar.dart
    │
    └── onboarding/
        ├── screens/
        │   ├── splash_screen.dart
        │   └── onboarding_screen.dart
        └── widgets/
            └── onboarding_page.dart
```

## 🎨 UI/UX Design System (EduCom Template Style)

### Colors
- **Primary**: #004AAD (Premium Blue)
- **Secondary**: #02B2E1 (Light Blue)
- **Success**: #34C759 (Green)
- **Gradients**: Modern gradients for cards & buttons
- **Neumorphism**: Subtle shadows & highlights
- **Glassmorphism**: Frosted glass effects

### Typography
- **Headings**: Bold, Modern Sans
- **Body**: Clean, Readable
- **Sizes**: Responsive scaling

### Components
- **Cards**: Rounded corners, subtle shadows
- **Buttons**: Gradient backgrounds, smooth animations
- **Inputs**: Modern borders, focus states
- **Navigation**: Bottom nav (mobile), Sidebar (web)

## 🔐 Security Features

1. **Device Restriction**: First device ID saved, second blocked
2. **Screenshot Blocking**: For student lessons
3. **No Downloads**: Prevent content saving
4. **Secure Storage**: Sensitive data encryption

## 📊 State Management

Using **Provider** pattern:
- Separate providers for each feature
- Centralized state management
- Easy testing & debugging

## 🗄️ Firebase Structure

```
firestore/
├── users/              # User profiles
├── courses/            # Course data
├── lessons/            # Lesson content
├── quizzes/            # Quiz questions
├── enrollments/        # Student enrollments
├── devices/            # Device registrations
├── notifications/      # User notifications
├── sales/              # Sales records
└── referrals/          # Referral codes
```
