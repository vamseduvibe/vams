import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a coupon batch created by Main Manager
class CouponBatchModel {
  final String id;
  final String baseCode; // e.g., "BKB"
  final double discountPercent;
  final DateTime expiryDate;
  final List<String> assignedZones; // e.g., ["Thrissur", "Kochi", "Calicut"]
  final String createdBy; // Main Manager UID
  final String createdByName; // Main Manager name
  final DateTime createdAt;
  final bool isActive;
  final int? maxUses; // Optional: max total uses across all codes
  final String? description;

  CouponBatchModel({
    required this.id,
    required this.baseCode,
    required this.discountPercent,
    required this.expiryDate,
    required this.assignedZones,
    required this.createdBy,
    required this.createdByName,
    required this.createdAt,
    this.isActive = true,
    this.maxUses,
    this.description,
  });

  factory CouponBatchModel.fromMap(Map<String, dynamic> map, String id) {
    return CouponBatchModel(
      id: id,
      baseCode: map['baseCode'] ?? '',
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      expiryDate: (map['expiryDate'] as Timestamp).toDate(),
      assignedZones: List<String>.from(map['assignedZones'] ?? []),
      createdBy: map['createdBy'] ?? '',
      createdByName: map['createdByName'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isActive: map['isActive'] ?? true,
      maxUses: map['maxUses'],
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'baseCode': baseCode,
      'discountPercent': discountPercent,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'assignedZones': assignedZones,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
      'maxUses': maxUses,
      'description': description,
    };
  }

  bool get isExpired => DateTime.now().isAfter(expiryDate);
}

