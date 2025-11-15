import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/coupon_batch_model.dart';
import '../../models/coupon_code_model.dart';
import '../../models/coupon_usage_model.dart';
import 'dart:math';

class CouponService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  static const String couponBatchesCollection = 'coupon_batches';
  static const String couponCodesCollection = 'coupon_codes';
  static const String couponUsagesCollection = 'coupon_usages';

  // ========== COUPON BATCH OPERATIONS ==========

  /// Create a new coupon batch (Main Manager only)
  Future<Map<String, dynamic>> createCouponBatch({
    required String baseCode,
    required double discountPercent,
    required DateTime expiryDate,
    required List<String> assignedZones,
    required String createdBy,
    required String createdByName,
    int? maxUses,
    String? description,
  }) async {
    try {
      // Check if base code already exists
      final existingBatch = await _firestore
          .collection(couponBatchesCollection)
          .where('baseCode', isEqualTo: baseCode.toUpperCase())
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (existingBatch.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'Base code already exists. Please use a different code.',
        };
      }

      final batchData = {
        'baseCode': baseCode.toUpperCase(),
        'discountPercent': discountPercent,
        'expiryDate': Timestamp.fromDate(expiryDate),
        'assignedZones': assignedZones,
        'createdBy': createdBy,
        'createdByName': createdByName,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'maxUses': maxUses,
        'description': description,
      };

      final docRef = await _firestore
          .collection(couponBatchesCollection)
          .add(batchData);

      return {
        'success': true,
        'message': 'Coupon batch created successfully',
        'batchId': docRef.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating coupon batch: ${e.toString()}',
      };
    }
  }

  /// Get all coupon batches (for Main Manager)
  Stream<List<CouponBatchModel>> getCouponBatches({String? createdBy}) {
    Query query = _firestore
        .collection(couponBatchesCollection)
        .orderBy('createdAt', descending: true);

    if (createdBy != null) {
      query = query.where('createdBy', isEqualTo: createdBy);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CouponBatchModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  /// Get coupon batch by ID
  Future<CouponBatchModel?> getCouponBatch(String batchId) async {
    try {
      final doc = await _firestore
          .collection(couponBatchesCollection)
          .doc(batchId)
          .get();

      if (!doc.exists) return null;
      return CouponBatchModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      return null;
    }
  }

  // ========== COUPON CODE OPERATIONS ==========

  /// Create zonal coupon code (Main Manager assigns to Zonal Manager)
  Future<Map<String, dynamic>> createZonalCouponCode({
    required String batchId,
    required String zone,
    required String assignedTo,
    required String assignedToName,
    required String assignedBy,
    required String assignedByName,
    required double discountPercent,
    int maxUses = 100,
  }) async {
    try {
      final batch = await getCouponBatch(batchId);
      if (batch == null) {
        return {
          'success': false,
          'message': 'Coupon batch not found',
        };
      }

      if (!batch.assignedZones.contains(zone)) {
        return {
          'success': false,
          'message': 'Zone not assigned to this batch',
        };
      }

      // Generate zonal code: BASE-ZONE + random number
      final zoneCode = _getZoneCode(zone);
      final randomNum = _generateRandomNumber(2);
      final code = '${batch.baseCode}-$zoneCode$randomNum';

      // Check if code already exists
      final existing = await _firestore
          .collection(couponCodesCollection)
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        // Retry with different number
        final newRandomNum = _generateRandomNumber(2);
        final newCode = '${batch.baseCode}-$zoneCode$newRandomNum';
        return await _createCouponCodeDocument(
          code: newCode,
          batchId: batchId,
          baseCode: batch.baseCode,
          zone: zone,
          assignedTo: assignedTo,
          assignedToName: assignedToName,
          assignedBy: assignedBy,
          assignedByName: assignedByName,
          discountPercent: discountPercent,
          maxUses: maxUses,
          level: 'zonal',
        );
      }

      return await _createCouponCodeDocument(
        code: code,
        batchId: batchId,
        baseCode: batch.baseCode,
        zone: zone,
        assignedTo: assignedTo,
        assignedToName: assignedToName,
        assignedBy: assignedBy,
        assignedByName: assignedByName,
        discountPercent: discountPercent,
        maxUses: maxUses,
        level: 'zonal',
      );
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating zonal coupon: ${e.toString()}',
      };
    }
  }

  /// Create local coupon code (Zonal Manager assigns to Local Manager/Ambassador)
  Future<Map<String, dynamic>> createLocalCouponCode({
    required String parentCodeId,
    required String localManagerName,
    required String assignedTo,
    required String assignedToName,
    required String assignedBy,
    required String assignedByName,
    required double discountPercent,
    int maxUses = 50,
  }) async {
    try {
      // Get parent code
      final parentDoc = await _firestore
          .collection(couponCodesCollection)
          .doc(parentCodeId)
          .get();

      if (!parentDoc.exists) {
        return {
          'success': false,
          'message': 'Parent coupon code not found',
        };
      }

      final parentData = parentDoc.data()!;
      final parentCode = parentData['code'] as String;
      final batchId = parentData['batchId'] as String;
      final baseCode = parentData['baseCode'] as String;

      // Generate local code: PARENT-SUBMANAGER + random number
      final subManagerCode = _getSubManagerCode(localManagerName);
      final randomNum = _generateRandomNumber(2);
      final code = '$parentCode-$subManagerCode$randomNum';

      // Check if code already exists
      final existing = await _firestore
          .collection(couponCodesCollection)
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        final newRandomNum = _generateRandomNumber(2);
        final newCode = '$parentCode-$subManagerCode$newRandomNum';
        return await _createCouponCodeDocument(
          code: newCode,
          batchId: batchId,
          baseCode: baseCode,
          parentCodeId: parentCodeId,
          localManagerName: localManagerName,
          assignedTo: assignedTo,
          assignedToName: assignedToName,
          assignedBy: assignedBy,
          assignedByName: assignedByName,
          discountPercent: discountPercent,
          maxUses: maxUses,
          level: 'local',
        );
      }

      return await _createCouponCodeDocument(
        code: code,
        batchId: batchId,
        baseCode: baseCode,
        parentCodeId: parentCodeId,
        localManagerName: localManagerName,
        assignedTo: assignedTo,
        assignedToName: assignedToName,
        assignedBy: assignedBy,
        assignedByName: assignedByName,
        discountPercent: discountPercent,
        maxUses: maxUses,
        level: 'local',
      );
    } catch (e) {
      return {
        'success': false,
        'message': 'Error creating local coupon: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> _createCouponCodeDocument({
    required String code,
    required String batchId,
    required String baseCode,
    String? zone,
    String? parentCodeId,
    String? localManagerName,
    required String assignedTo,
    required String assignedToName,
    required String assignedBy,
    required String assignedByName,
    required double discountPercent,
    required int maxUses,
    required String level,
  }) async {
    final codeData = {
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
      'assignedAt': FieldValue.serverTimestamp(),
      'maxUses': maxUses,
      'currentUses': 0,
      'isActive': true,
      'level': level,
      'discountPercent': discountPercent,
    };

    final docRef = await _firestore
        .collection(couponCodesCollection)
        .add(codeData);

    return {
      'success': true,
      'message': 'Coupon code created successfully',
      'codeId': docRef.id,
      'code': code,
    };
  }

  /// Get coupon codes assigned to a user
  Stream<List<CouponCodeModel>> getCouponCodes({
    required String assignedTo,
    String? level,
  }) {
    Query query = _firestore
        .collection(couponCodesCollection)
        .where('assignedTo', isEqualTo: assignedTo)
        .orderBy('assignedAt', descending: true);

    if (level != null) {
      query = query.where('level', isEqualTo: level);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CouponCodeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  /// Get child codes (local codes for a zonal code)
  Stream<List<CouponCodeModel>> getChildCouponCodes(String parentCodeId) {
    return _firestore
        .collection(couponCodesCollection)
        .where('parentCodeId', isEqualTo: parentCodeId)
        .orderBy('assignedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => CouponCodeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  /// Validate and apply coupon code
  Future<Map<String, dynamic>> validateAndApplyCoupon({
    required String code,
    required String userId,
    required String userEmail,
    required String userName,
    double? purchaseAmount,
    String? courseId,
  }) async {
    try {
      // Find coupon code
      final codeQuery = await _firestore
          .collection(couponCodesCollection)
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (codeQuery.docs.isEmpty) {
        return {
          'success': false,
          'message': 'Invalid coupon code',
        };
      }

      final codeDoc = codeQuery.docs.first;
      final codeData = codeDoc.data();
      final couponCode = CouponCodeModel.fromMap(codeData, codeDoc.id);

      // Check if code is active
      if (!couponCode.isActive) {
        return {
          'success': false,
          'message': 'This coupon code is no longer active',
        };
      }

      // Check if code is fully used
      if (couponCode.isFullyUsed) {
        return {
          'success': false,
          'message': 'This coupon code has reached its usage limit',
        };
      }

      // Check if batch is still valid
      final batch = await getCouponBatch(couponCode.batchId);
      if (batch == null || !batch.isActive || batch.isExpired) {
        return {
          'success': false,
          'message': 'This coupon code has expired',
        };
      }

      // Check if user already used this code
      final existingUsage = await _firestore
          .collection(couponUsagesCollection)
          .where('couponCodeId', isEqualTo: codeDoc.id)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (existingUsage.docs.isNotEmpty) {
        return {
          'success': false,
          'message': 'You have already used this coupon code',
        };
      }

      // Calculate discount
      final discountAmount = purchaseAmount != null
          ? (purchaseAmount * couponCode.discountPercent / 100)
          : 0.0;

      // Create usage record
      final usageData = {
        'couponCodeId': codeDoc.id,
        'couponCode': couponCode.code,
        'userId': userId,
        'userEmail': userEmail,
        'userName': userName,
        'usedAt': FieldValue.serverTimestamp(),
        'discountAmount': discountAmount,
        'purchaseAmount': purchaseAmount,
        'courseId': courseId,
        'batchId': couponCode.batchId,
        'zone': couponCode.zone,
        'managerId': couponCode.assignedTo,
        'managerName': couponCode.assignedToName,
      };

      await _firestore.collection(couponUsagesCollection).add(usageData);

      // Update coupon code usage count
      await codeDoc.reference.update({
        'currentUses': FieldValue.increment(1),
      });

      return {
        'success': true,
        'message': 'Coupon code applied successfully',
        'discountPercent': couponCode.discountPercent,
        'discountAmount': discountAmount,
        'couponCodeId': codeDoc.id,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error applying coupon: ${e.toString()}',
      };
    }
  }

  // ========== USAGE TRACKING ==========

  /// Get coupon usage statistics
  Future<Map<String, dynamic>> getCouponStatistics({
    String? batchId,
    String? managerId,
    String? zone,
  }) async {
    try {
      Query query = _firestore.collection(couponUsagesCollection);

      if (batchId != null) {
        query = query.where('batchId', isEqualTo: batchId);
      }
      if (managerId != null) {
        query = query.where('managerId', isEqualTo: managerId);
      }
      if (zone != null) {
        query = query.where('zone', isEqualTo: zone);
      }

      final snapshot = await query.get();
      final usages = snapshot.docs
          .map((doc) => CouponUsageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      final totalUses = usages.length;
      final totalDiscount = usages.fold<double>(
        0.0,
        (sum, usage) => sum + usage.discountAmount,
      );
      final totalSales = usages.fold<double>(
        0.0,
        (sum, usage) => sum + (usage.purchaseAmount ?? 0.0),
      );

      return {
        'success': true,
        'totalUses': totalUses,
        'totalDiscount': totalDiscount,
        'totalSales': totalSales,
        'usages': usages,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error fetching statistics: ${e.toString()}',
      };
    }
  }

  /// Get usage reports by manager/zone
  Stream<List<CouponUsageModel>> getUsageReports({
    String? batchId,
    String? managerId,
    String? zone,
  }) {
    Query query = _firestore
        .collection(couponUsagesCollection)
        .orderBy('usedAt', descending: true);

    if (batchId != null) {
      query = query.where('batchId', isEqualTo: batchId);
    }
    if (managerId != null) {
      query = query.where('managerId', isEqualTo: managerId);
    }
    if (zone != null) {
      query = query.where('zone', isEqualTo: zone);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CouponUsageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // ========== HELPER METHODS ==========

  String _getZoneCode(String zone) {
    // Convert zone name to code (e.g., "Thrissur" -> "THR", "Kochi" -> "KOC")
    final zoneMap = {
      'Thrissur': 'THR',
      'Kochi': 'KOC',
      'Calicut': 'CAL',
      'Trivandrum': 'TVM',
      'Kannur': 'KAN',
      'Kollam': 'KOL',
      'Palakkad': 'PAL',
      'Alappuzha': 'ALP',
    };
    return zoneMap[zone] ?? zone.substring(0, 3).toUpperCase();
  }

  String _getSubManagerCode(String name) {
    // Get first 3-4 letters of name in uppercase
    return name.length >= 3
        ? name.substring(0, 3).toUpperCase()
        : name.toUpperCase();
  }

  String _generateRandomNumber(int digits) {
    final random = Random();
    final min = pow(10, digits - 1).toInt();
    final max = pow(10, digits).toInt() - 1;
    return (random.nextInt(max - min + 1) + min).toString();
  }
}

