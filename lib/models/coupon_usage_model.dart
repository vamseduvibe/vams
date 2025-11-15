import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a coupon usage record when a student applies a coupon
class CouponUsageModel {
  final String id;
  final String couponCodeId; // Reference to CouponCodeModel
  final String couponCode; // The actual code used
  final String userId; // Student who used it
  final String userEmail;
  final String userName;
  final DateTime usedAt;
  final double discountAmount;
  final double? purchaseAmount; // If applicable
  final String? courseId; // If used for course enrollment
  final String? batchId; // Reference to batch for reporting
  final String? zone; // Zone for reporting
  final String? managerId; // Manager who owns this code
  final String? managerName;

  CouponUsageModel({
    required this.id,
    required this.couponCodeId,
    required this.couponCode,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.usedAt,
    required this.discountAmount,
    this.purchaseAmount,
    this.courseId,
    this.batchId,
    this.zone,
    this.managerId,
    this.managerName,
  });

  factory CouponUsageModel.fromMap(Map<String, dynamic> map, String id) {
    return CouponUsageModel(
      id: id,
      couponCodeId: map['couponCodeId'] ?? '',
      couponCode: map['couponCode'] ?? '',
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userName: map['userName'] ?? '',
      usedAt: (map['usedAt'] as Timestamp).toDate(),
      discountAmount: (map['discountAmount'] ?? 0).toDouble(),
      purchaseAmount: map['purchaseAmount']?.toDouble(),
      courseId: map['courseId'],
      batchId: map['batchId'],
      zone: map['zone'],
      managerId: map['managerId'],
      managerName: map['managerName'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'couponCodeId': couponCodeId,
      'couponCode': couponCode,
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'usedAt': Timestamp.fromDate(usedAt),
      'discountAmount': discountAmount,
      'purchaseAmount': purchaseAmount,
      'courseId': courseId,
      'batchId': batchId,
      'zone': zone,
      'managerId': managerId,
      'managerName': managerName,
    };
  }
}

