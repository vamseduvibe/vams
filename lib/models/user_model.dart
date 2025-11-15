import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String? phoneNumber;
  final String displayName;
  final String role;
  final String? profileImageUrl;
  final bool isDemo;
  final String? deviceId;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  // Student/Parent specific
  final String? parentEmail;
  final String? studentId;

  // Teacher specific
  final String? teacherId;
  final List<String>? assignedCourses;

  // Sales/Executive specific
  final String? referralCode;
  final String? managerId;
  final double? salesTarget;
  final double? currentSales;

  // Manager specific
  final List<String>? executiveIds;
  final String? region;

  UserModel({
    required this.uid,
    required this.email,
    this.phoneNumber,
    required this.displayName,
    required this.role,
    this.profileImageUrl,
    this.isDemo = false,
    this.deviceId,
    required this.createdAt,
    this.lastLoginAt,
    this.parentEmail,
    this.studentId,
    this.teacherId,
    this.assignedCourses,
    this.referralCode,
    this.managerId,
    this.salesTarget,
    this.currentSales,
    this.executiveIds,
    this.region,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'],
      displayName: map['displayName'] ?? '',
      role: map['role'] ?? 'student',
      profileImageUrl: map['profileImageUrl'],
      isDemo: map['isDemo'] ?? false,
      deviceId: map['deviceId'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (map['lastLoginAt'] as Timestamp?)?.toDate(),
      parentEmail: map['parentEmail'],
      studentId: map['studentId'],
      teacherId: map['teacherId'],
      assignedCourses: map['assignedCourses'] != null
          ? List<String>.from(map['assignedCourses'])
          : null,
      referralCode: map['referralCode'],
      managerId: map['managerId'],
      salesTarget: map['salesTarget']?.toDouble(),
      currentSales: map['currentSales']?.toDouble(),
      executiveIds: map['executiveIds'] != null
          ? List<String>.from(map['executiveIds'])
          : null,
      region: map['region'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'role': role,
      'profileImageUrl': profileImageUrl,
      'isDemo': isDemo,
      'deviceId': deviceId,
      'createdAt': createdAt,
      'lastLoginAt': lastLoginAt,
      'parentEmail': parentEmail,
      'studentId': studentId,
      'teacherId': teacherId,
      'assignedCourses': assignedCourses,
      'referralCode': referralCode,
      'managerId': managerId,
      'salesTarget': salesTarget,
      'currentSales': currentSales,
      'executiveIds': executiveIds,
      'region': region,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? phoneNumber,
    String? displayName,
    String? role,
    String? profileImageUrl,
    bool? isDemo,
    String? deviceId,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? parentEmail,
    String? studentId,
    String? teacherId,
    List<String>? assignedCourses,
    String? referralCode,
    String? managerId,
    double? salesTarget,
    double? currentSales,
    List<String>? executiveIds,
    String? region,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isDemo: isDemo ?? this.isDemo,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      parentEmail: parentEmail ?? this.parentEmail,
      studentId: studentId ?? this.studentId,
      teacherId: teacherId ?? this.teacherId,
      assignedCourses: assignedCourses ?? this.assignedCourses,
      referralCode: referralCode ?? this.referralCode,
      managerId: managerId ?? this.managerId,
      salesTarget: salesTarget ?? this.salesTarget,
      currentSales: currentSales ?? this.currentSales,
      executiveIds: executiveIds ?? this.executiveIds,
      region: region ?? this.region,
    );
  }
}
