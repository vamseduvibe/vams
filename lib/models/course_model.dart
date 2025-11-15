import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String teacherId;
  final String teacherName;
  final double price;
  final double? discountPrice;
  final int duration; // in minutes
  final int totalLessons;
  final List<String> lessons;
  final bool isPublished;
  final bool isDemo;
  final DateTime? publishedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.teacherId,
    required this.teacherName,
    required this.price,
    this.discountPrice,
    required this.duration,
    required this.totalLessons,
    required this.lessons,
    this.isPublished = false,
    this.isDemo = false,
    this.publishedAt,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  factory CourseModel.fromMap(Map<String, dynamic> map, String id) {
    return CourseModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: map['discountPrice']?.toDouble(),
      duration: map['duration'] ?? 0,
      totalLessons: map['totalLessons'] ?? 0,
      lessons: map['lessons'] != null ? List<String>.from(map['lessons']) : [],
      isPublished: map['isPublished'] ?? false,
      isDemo: map['isDemo'] ?? false,
      publishedAt: (map['publishedAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      metadata: map['metadata'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'price': price,
      'discountPrice': discountPrice,
      'duration': duration,
      'totalLessons': totalLessons,
      'lessons': lessons,
      'isPublished': isPublished,
      'isDemo': isDemo,
      'publishedAt': publishedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now(),
      'metadata': metadata,
    };
  }
}

