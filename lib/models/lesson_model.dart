import 'package:cloud_firestore/cloud_firestore.dart';

enum LessonStatus { pending, approved, rejected, published }

class LessonModel {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final String? videoUrl;
  final String? summaryUrl;
  final int duration; // in minutes
  final int order;
  final String teacherId;
  final LessonStatus status;
  final String? rejectionReason;
  final DateTime? scheduledPublishDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isProtected; // For screenshot blocking

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    required this.description,
    this.videoUrl,
    this.summaryUrl,
    required this.duration,
    required this.order,
    required this.teacherId,
    this.status = LessonStatus.pending,
    this.rejectionReason,
    this.scheduledPublishDate,
    required this.createdAt,
    this.updatedAt,
    this.isProtected = true,
  });

  factory LessonModel.fromMap(Map<String, dynamic> map, String id) {
    return LessonModel(
      id: id,
      courseId: map['courseId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      videoUrl: map['videoUrl'],
      summaryUrl: map['summaryUrl'],
      duration: map['duration'] ?? 0,
      order: map['order'] ?? 0,
      teacherId: map['teacherId'] ?? '',
      status: LessonStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => LessonStatus.pending,
      ),
      rejectionReason: map['rejectionReason'],
      scheduledPublishDate:
          (map['scheduledPublishDate'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      isProtected: map['isProtected'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'summaryUrl': summaryUrl,
      'duration': duration,
      'order': order,
      'teacherId': teacherId,
      'status': status.toString().split('.').last,
      'rejectionReason': rejectionReason,
      'scheduledPublishDate': scheduledPublishDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
      'isProtected': isProtected,
    };
  }
}

