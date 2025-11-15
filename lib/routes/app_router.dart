import 'package:flutter/material.dart';
import '../core/constants/route_constants.dart';
import '../core/constants/user_roles.dart';
import '../modules/auth/screens/auth_screen.dart';
import '../modules/onboarding/screens/splash_screen.dart';
import '../modules/onboarding/screens/onboarding_screen.dart';
import '../modules/student/screens/student_home_screen.dart';
import '../modules/student/screens/course_detail_screen.dart';
import '../modules/student/screens/course_listing_screen.dart';
import '../modules/student/screens/grade_levels_screen.dart';
import '../modules/student/screens/subjects_screen.dart';
import '../modules/student/screens/subject_detail_screen.dart';
import '../modules/student/screens/medium_selection_screen.dart';
import '../modules/student/screens/state_syllabus_screen.dart';
import '../modules/student/screens/cbse_syllabus_screen.dart';
import '../modules/student/screens/psc_syllabus_screen.dart';
import '../modules/student/screens/apply_coupon_screen.dart';
import '../modules/student/screens/lesson_player_screen.dart';
import '../modules/student/screens/lesson_summary_screen.dart';
import '../modules/student/screens/quiz_screen.dart';
import '../models/grade_level_model.dart';
import '../models/subject_model.dart';
import '../modules/teacher/screens/teacher_dashboard_screen.dart';
import '../modules/teacher/screens/upload_lesson_screen.dart';
import '../modules/teacher/screens/upload_status_screen.dart';
import '../modules/teacher/screens/my_courses_screen.dart';
import '../modules/admin/screens/admin_dashboard_screen.dart';
import '../modules/admin/screens/user_management_screen.dart';
import '../modules/admin/screens/course_management_screen.dart';
import '../modules/admin/screens/reports_screen.dart';
import '../modules/admin/screens/coupon_batch_management_screen.dart';
import '../modules/admin/screens/coupon_reports_screen.dart';
import '../modules/manager/screens/manager_dashboard_screen.dart';
import '../modules/manager/screens/team_performance_screen.dart';
import '../modules/manager/screens/assign_targets_screen.dart';
import '../modules/manager/screens/region_reports_screen.dart';
import '../modules/manager/screens/zonal_coupon_management_screen.dart';
import '../modules/executive/screens/executive_dashboard_screen.dart';
import '../modules/executive/screens/my_sales_screen.dart';
import '../modules/executive/screens/generate_referral_screen.dart';
import '../modules/executive/screens/local_coupon_view_screen.dart';
import '../modules/publish_admin/screens/publish_admin_dashboard_screen.dart';
import '../modules/publish_admin/screens/pending_approvals_screen.dart';
import '../modules/publish_admin/screens/content_schedule_screen.dart';
import '../modules/publish_admin/screens/published_content_screen.dart';
import '../modules/publish_admin/screens/rejected_content_screen.dart';
import '../modules/parent/screens/parent_dashboard_screen.dart';
import '../modules/parent/screens/child_progress_screen.dart';
import '../modules/common/screens/profile_screen.dart';
import '../modules/common/screens/settings_screen.dart';
import '../modules/common/screens/notifications_screen.dart';
import '../modules/student/screens/parent_view_screen.dart';
import '../modules/course_management/screens/create_course_screen.dart';
import '../modules/course_management/screens/lesson_management_screen.dart';
import '../modules/course_management/screens/add_lesson_screen.dart';
import '../modules/course_management/screens/create_quiz_screen.dart';
import '../models/course_model.dart';

class AppRouter {
  // Get initial route based on user role
  static String getRouteForRole(String role) {
    switch (role) {
      case UserRole.student:
        return RouteConstants.studentDashboard;
      case UserRole.parent:
        return RouteConstants.parentDashboard;
      case UserRole.teacher:
        return RouteConstants.teacherDashboard;
      case UserRole.publishAdmin:
        return RouteConstants.publishAdminDashboard;
      case UserRole.admin:
        return RouteConstants.adminDashboard;
      case UserRole.manager:
        return RouteConstants.managerDashboard;
      case UserRole.executive:
        return RouteConstants.executiveDashboard;
      default:
        return RouteConstants.login;
    }
  }

  // Navigate based on role
  static void navigateToRoleDashboard(BuildContext context, String role) {
    final route = getRouteForRole(role);
    Navigator.of(context).pushReplacementNamed(route);
  }

  // Route generator for MaterialApp
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteConstants.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case RouteConstants.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case RouteConstants.login:
        return MaterialPageRoute(builder: (_) => const AuthScreen());

      case RouteConstants.studentDashboard:
        return MaterialPageRoute(builder: (_) => const StudentHomeScreen());

      case RouteConstants.studentCourses:
        return MaterialPageRoute(
          builder: (_) => const CourseListingScreen(),
        );

      case RouteConstants.gradeLevels:
        return MaterialPageRoute(
          builder: (_) => const GradeLevelsScreen(),
        );

      case RouteConstants.subjects:
        final gradeLevel = settings.arguments;
        if (gradeLevel is GradeLevelModel) {
          return MaterialPageRoute(
            builder: (_) => SubjectsScreen(gradeLevel: gradeLevel),
          );
        }
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Subjects')),
            body: const Center(child: Text('Grade level not found')),
          ),
        );

      case RouteConstants.subjectDetail:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          final gradeLevel = args['gradeLevel'] as GradeLevelModel?;
          final subject = args['subject'] as SubjectModel?;
          final initialTab = args['initialTab'] as String?;
          if (gradeLevel != null && subject != null) {
            return MaterialPageRoute(
              builder: (_) => SubjectDetailScreen(
                gradeLevel: gradeLevel,
                subject: subject,
                initialTab: initialTab,
              ),
            );
          }
        }
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Subject Detail')),
            body: const Center(child: Text('Subject not found')),
          ),
        );

      case RouteConstants.courseDetail:
        final course = settings.arguments;
        if (course is CourseModel) {
          return MaterialPageRoute(
            builder: (_) => CourseDetailScreen(course: course),
          );
        }
        // Return placeholder if no course provided
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Course Detail')),
            body: const Center(child: Text('Course not found')),
          ),
        );

      case RouteConstants.lessonPlayer:
        final lessonId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => LessonPlayerScreen(lessonId: lessonId),
        );

      case RouteConstants.lessonSummary:
        final lessonId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => LessonSummaryScreen(lessonId: lessonId),
        );

      case RouteConstants.quiz:
        final lessonId = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => QuizScreen(lessonId: lessonId),
        );

      case RouteConstants.parentView:
        return MaterialPageRoute(builder: (_) => const ParentViewScreen());

      case RouteConstants.mediumSelection:
        return MaterialPageRoute(builder: (_) => const MediumSelectionScreen());

      case RouteConstants.stateSyllabus:
        final medium = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => StateSyllabusScreen(medium: medium),
        );

      case RouteConstants.cbseSyllabus:
        return MaterialPageRoute(builder: (_) => const CbseSyllabusScreen());

      case RouteConstants.pscSyllabus:
        return MaterialPageRoute(builder: (_) => const PscSyllabusScreen());

      case RouteConstants.applyCoupon:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ApplyCouponScreen(
            purchaseAmount: args?['purchaseAmount'] as double?,
            courseId: args?['courseId'] as String?,
          ),
        );

      case RouteConstants.teacherDashboard:
        return MaterialPageRoute(
            builder: (_) => const TeacherDashboardScreen());

      case RouteConstants.uploadLesson:
        final uploadArgs = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => UploadLessonScreen(
            courseId: uploadArgs?['courseId'],
            lessonData: uploadArgs?['lessonData'],
          ),
        );

      case RouteConstants.uploadStatus:
        return MaterialPageRoute(
          builder: (_) => const UploadStatusScreen(),
        );

      case RouteConstants.myCourses:
        return MaterialPageRoute(
          builder: (_) => const MyCoursesScreen(),
        );

      // Admin Routes
      case RouteConstants.adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());

      case RouteConstants.userManagement:
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());

      case RouteConstants.courseManagement:
        return MaterialPageRoute(
            builder: (_) => const CourseManagementScreen());

      case RouteConstants.reports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());

      case RouteConstants.couponBatchManagement:
        return MaterialPageRoute(
            builder: (_) => const CouponBatchManagementScreen());

      case RouteConstants.couponReports:
        return MaterialPageRoute(builder: (_) => const CouponReportsScreen());

      // Manager Routes
      case RouteConstants.managerDashboard:
        return MaterialPageRoute(
            builder: (_) => const ManagerDashboardScreen());

      case RouteConstants.teamPerformance:
        return MaterialPageRoute(builder: (_) => const TeamPerformanceScreen());

      case RouteConstants.assignTargets:
        return MaterialPageRoute(builder: (_) => const AssignTargetsScreen());

      case RouteConstants.regionReports:
        return MaterialPageRoute(builder: (_) => const RegionReportsScreen());

      case RouteConstants.zonalCouponManagement:
        return MaterialPageRoute(
            builder: (_) => const ZonalCouponManagementScreen());

      // Executive Routes
      case RouteConstants.executiveDashboard:
        return MaterialPageRoute(
            builder: (_) => const ExecutiveDashboardScreen());

      case RouteConstants.mySales:
        return MaterialPageRoute(builder: (_) => const MySalesScreen());

      case RouteConstants.generateReferral:
        return MaterialPageRoute(
            builder: (_) => const GenerateReferralScreen());

      case RouteConstants.localCouponView:
        return MaterialPageRoute(builder: (_) => const LocalCouponViewScreen());

      // Publish Admin Routes
      case RouteConstants.publishAdminDashboard:
        return MaterialPageRoute(
            builder: (_) => const PublishAdminDashboardScreen());

      case RouteConstants.pendingApprovals:
        return MaterialPageRoute(
            builder: (_) => const PendingApprovalsScreen());

      case RouteConstants.contentSchedule:
        return MaterialPageRoute(builder: (_) => const ContentScheduleScreen());

      case RouteConstants.publishedContent:
        return MaterialPageRoute(
            builder: (_) => const PublishedContentScreen());

      case RouteConstants.rejectedContent:
        return MaterialPageRoute(builder: (_) => const RejectedContentScreen());

      // Parent Routes
      case RouteConstants.parentDashboard:
        return MaterialPageRoute(builder: (_) => const ParentDashboardScreen());

      case RouteConstants.childProgress:
        return MaterialPageRoute(builder: (_) => const ChildProgressScreen());

      // Common Routes
      case RouteConstants.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case RouteConstants.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case RouteConstants.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());

      // Course Management Routes
      case RouteConstants.createCourse:
        return MaterialPageRoute(builder: (_) => const CreateCourseScreen());

      case RouteConstants.editCourse:
        final courseData = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => CreateCourseScreen(
                  isEditMode: true,
                  courseData: courseData,
                ));

      case RouteConstants.lessonManagement:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => LessonManagementScreen(
                  courseId: args?['courseId'] ?? '',
                  courseTitle: args?['courseTitle'] ?? 'Course',
                ));

      case RouteConstants.addLesson:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => AddLessonScreen(
                  courseId: args?['courseId'] ?? '',
                  courseTitle: args?['courseTitle'] ?? 'Course',
                ));

      case RouteConstants.editLesson:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => AddLessonScreen(
                  courseId: args?['courseId'] ?? '',
                  courseTitle: args?['courseTitle'] ?? 'Course',
                  lessonData: args?['lessonData'],
                ));

      case RouteConstants.createQuiz:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
            builder: (_) => CreateQuizScreen(
                  lessonId: args?['lessonId'] ?? '',
                  lessonTitle: args?['lessonTitle'] ?? 'Lesson',
                  courseId: args?['courseId'] ?? '',
                ));

      // Add other routes here as they are created
      // For now, return a placeholder
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
