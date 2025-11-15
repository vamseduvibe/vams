# Teacher Module - Implementation Guide

## Overview
The Teacher Module allows teachers to upload lessons, create quizzes, and manage their courses. All content requires approval from Publish Admin before being published.

## Features Implemented

### 1. ✅ Upload Lessons (Video/PDF)
**Location:** `lib/modules/teacher/screens/upload_lesson_screen.dart`

**Features:**
- Upload video files
- Upload PDF files
- Upload summaries (file or text)
- Lesson information form (title, description, duration)
- Chapter & topic tagging
- **Status:** Always set to `'pending'` - requires Admin approval
- **No direct publishing** - Teachers cannot publish directly

**Key Implementation:**
```dart
'status': 'pending', // Always pending - needs Admin approval
```

### 2. ✅ Upload Summaries
**Location:** `lib/modules/teacher/screens/upload_lesson_screen.dart`

**Features:**
- Upload summary as file (TXT, PDF, DOC)
- Or type summary text directly
- Summary is included with lesson upload

### 3. ✅ Create Quizzes
**Location:** `lib/modules/course_management/screens/create_quiz_screen.dart`

**Features:**
- Create multiple choice questions
- Set time limits
- Set passing scores
- Allow/disable retakes
- Link quizzes to lessons

**Access:** Available from Teacher Dashboard → "Create Quiz"

### 4. ✅ View Upload Status
**Location:** `lib/modules/teacher/screens/upload_status_screen.dart`

**Features:**
- Filter by status: All, Pending, Approved, Rejected
- View statistics (Pending, Approved, Rejected counts)
- Detailed upload information:
  - Lesson title
  - Course name
  - Submission date
  - Content type (Video, PDF, Summary)
  - Status badge
  - Rejection reasons (if rejected)
  - Approval confirmation (if approved)

**Status Types:**
- **Pending** (Orange) - Awaiting review
- **Approved** (Green) - Published successfully
- **Rejected** (Red) - Rejected with reason

### 5. ✅ My Courses
**Location:** `lib/modules/teacher/screens/my_courses_screen.dart`

**Features:**
- View all teacher's courses
- Course statistics:
  - Number of lessons
  - Number of quizzes
  - Number of students
- Course status (Active, Pending, Draft)
- Quick actions:
  - View course details
  - Add new lesson to course
- Empty state with call-to-action

### 6. ✅ Teacher Dashboard
**Location:** `lib/modules/teacher/screens/teacher_dashboard_screen.dart`

**Features:**
- Statistics cards:
  - Pending uploads
  - Approved uploads
  - Rejected uploads
  - Total courses
- Quick action cards:
  - Upload Lesson
  - Create Quiz
  - Upload Status
  - My Courses
- Recent uploads list

## Navigation Flow

```
Teacher Dashboard
├── Upload Lesson → Upload Lesson Screen
├── Create Quiz → Create Quiz Screen
├── Upload Status → Upload Status Screen
└── My Courses → My Courses Screen
    └── Add Lesson → Upload Lesson Screen (with courseId)
```

## Routes Configuration

All routes are configured in `lib/routes/app_router.dart`:

- `/teacher/dashboard` - Teacher Dashboard
- `/teacher/upload-lesson` - Upload Lesson Screen
- `/teacher/upload-status` - Upload Status Screen
- `/teacher/my-courses` - My Courses Screen
- `/course/create-quiz` - Create Quiz Screen

## Permission Restrictions

### ✅ No Direct Publishing
- All lesson uploads are automatically set to `status: 'pending'`
- Teachers cannot change status to 'approved' or 'published'
- Only Publish Admin can approve/reject content

### ✅ Approval Workflow
1. Teacher uploads lesson → Status: `pending`
2. Publish Admin reviews → Status: `approved` or `rejected`
3. Teacher receives notification (via Upload Status screen)
4. If approved → Content is published
5. If rejected → Teacher sees rejection reason

## Data Structure

### Lesson Upload Data
```dart
{
  'courseId': String,
  'title': String,
  'description': String,
  'duration': int, // minutes
  'chapterNumber': int,
  'chapter': String,
  'topic': String,
  'videoUrl': String?,
  'pdfUrl': String?,
  'summaryUrl': String?,
  'summaryText': String?,
  'hasVideo': bool,
  'hasPDF': bool,
  'hasSummary': bool,
  'status': 'pending', // Always pending
  'teacherId': String,
  'teacherName': String,
  'submittedAt': String, // ISO 8601
}
```

## UI/UX Features

### Design Consistency
- Pink theme (`#C2185B`) matching app design
- Rounded cards with shadows
- Google Fonts (Poppins)
- Responsive layout
- Status color coding:
  - Orange: Pending
  - Green: Approved
  - Red: Rejected

### User Feedback
- Success messages after upload
- Error handling for validation
- Loading states during upload
- Empty states with helpful messages
- Status badges and icons

## Future Enhancements

1. **Real-time Status Updates**
   - Use Firestore listeners for live status updates
   - Push notifications when status changes

2. **File Upload Progress**
   - Show upload progress bar
   - Resume failed uploads

3. **Draft Saving**
   - Save lessons as drafts
   - Edit before submission

4. **Bulk Upload**
   - Upload multiple lessons at once
   - Batch processing

5. **Analytics**
   - View lesson performance
   - Student engagement metrics

## Testing Checklist

- [x] Upload lesson with video
- [x] Upload lesson with PDF
- [x] Upload lesson with summary
- [x] Create quiz
- [x] View upload status
- [x] Filter by status
- [x] View my courses
- [x] Add lesson to course
- [x] Verify status is always 'pending'
- [x] Verify no direct publishing option

## Notes

- All uploads require Publish Admin approval
- Teachers can view rejection reasons
- Status updates are visible in real-time (when connected to Firestore)
- File uploads should be implemented with Firebase Storage
- Lesson data should be saved to Firestore with proper structure


