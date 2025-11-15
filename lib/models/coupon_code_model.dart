import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents an individual coupon code (can be zonal or local level)
class CouponCodeModel {
  final String id;
  final String code; // Full code e.g., "BKB-THR10", "BKB-THR-SONA20"
  final String batchId; // Reference to CouponBatchModel
  final String baseCode; // e.g., "BKB"
  final String? parentCodeId; // For hierarchical structure (local codes have zonal parent)
  final String? zone; // Zone name if zonal code
  final String? localManagerName; // Name if local code
  final String assignedTo; // Manager/Executive UID
  final String assignedToName; // Manager/Executive name
  final String assignedBy; // Who assigned this code
  final String assignedByName; // Name of assigner
  final DateTime assignedAt;
  final int maxUses; // Max times this code can be used
  final int currentUses; // Current usage count
  final bool isActive;
  final String level; // 'zonal' or 'local'
  final double discountPercent;

  CouponCodeModel({
    required this.id,
    required this.code,
    required this.batchId,
    required this.baseCode,
    this.parentCodeId,
    this.zone,
    this.localManagerName,
    required this.assignedTo,
    required this.assignedToName,
    required this.assignedBy,
    required this.assignedByName,
    required this.assignedAt,
    this.maxUses = 100,
    this.currentUses = 0,
    this.isActive = true,
    required this.level,
    required this.discountPercent,
  });

  factory CouponCodeModel.fromMap(Map<String, dynamic> map, String id) {
    return CouponCodeModel(
      id: id,
      code: map['code'] ?? '',
      batchId: map['batchId'] ?? '',
      baseCode: map['baseCode'] ?? '',
      parentCodeId: map['parentCodeId'],
      zone: map['zone'],
      localManagerName: map['localManagerName'],
      assignedTo: map['assignedTo'] ?? '',
      assignedToName: map['assignedToName'] ?? '',
      assignedBy: map['assignedBy'] ?? '',
      assignedByName: map['assignedByName'] ?? '',
      assignedAt: (map['assignedAt'] as Timestamp).toDate(),
      maxUses: map['maxUses'] ?? 100,
      currentUses: map['currentUses'] ?? 0,
      isActive: map['isActive'] ?? true,
      level: map['level'] ?? 'zonal',
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'batchId': batchId,
      'baseCode': baseCode,
      'parentCodeId': parentCodeId,
      'zone': zone,
      'localManagerName': localManagerName,
      'assignedTo': assignedTo,
      'assignedToName': assignedToName,
      'assignedBy': assignedBy,
      'assignedByName': assignedByName,
      'assignedAt': Timestamp.fromDate(assignedAt),
      'maxUses': maxUses,
      'currentUses': currentUses,
      'isActive': isActive,
      'level': level,
      'discountPercent': discountPercent,
    };
  }

  bool get canBeUsed => isActive && currentUses < maxUses;
  bool get isFullyUsed => currentUses >= maxUses;
}

