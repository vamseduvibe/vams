import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceModel {
  final String id;
  final String userId;
  final String deviceId;
  final String deviceName;
  final String platform;
  final bool isActive;
  final DateTime lastActiveAt;
  final DateTime createdAt;

  DeviceModel({
    required this.id,
    required this.userId,
    required this.deviceId,
    required this.deviceName,
    required this.platform,
    this.isActive = true,
    required this.lastActiveAt,
    required this.createdAt,
  });

  factory DeviceModel.fromMap(Map<String, dynamic> map, String id) {
    return DeviceModel(
      id: id,
      userId: map['userId'] ?? '',
      deviceId: map['deviceId'] ?? '',
      deviceName: map['deviceName'] ?? '',
      platform: map['platform'] ?? '',
      isActive: map['isActive'] ?? false,
      lastActiveAt:
          (map['lastActiveAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'platform': platform,
      'isActive': isActive,
      'lastActiveAt': lastActiveAt,
      'createdAt': createdAt,
    };
  }
}

